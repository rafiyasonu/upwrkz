import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Utils/auth_user.dart';
import 'core/localization/t.dart';
import 'core/localization/translation_service.dart';
import 'core/routes/smooth_route.dart';
import 'core/services/pusher_service.dart';
import 'core/session/session.dart';
import 'core/theme/theme.dart';
import 'features/introduction/presentation/pages/splash_screen.dart';
import 'features/chatboat/presentation/pages/chat_screen.dart';
import 'features/project_screens_freelancer/presentation/pages/offer_details.dart';
import 'features/project_screens_employer/presentation/pages/offer_detail_employer.dart';
import 'features/contract/presentation/pages/contract_screen.dart';
import 'features/project_screens_freelancer/data/models/offer_model.dart';

/// ✅ Global Navigator Key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// ✅ Global Route Observer
final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// ================= LANGUAGE INITIALIZATION (FIRST) =================
  String savedLanguage = "en";
  try {
    // Initialize SharedPreferences
    final prefs = await SharedPreferences.getInstance();

    // Initialize translation service (loads cache and API translations)
    await TranslationService.init();

    savedLanguage = prefs.getString("app_language") ?? "en";
    debugPrint('✅ Language initialized: $savedLanguage');
  } catch (e) {
    debugPrint('❌ Failed to initialize language: $e');
  }

  /// ================= SESSION INITIALIZATION =================
  try {
    // Initialize user session (load from storage)
    await userSession.init();
    debugPrint('✅ Session initialized - Member ID: ${userSession.memberId}');
  } catch (e) {
    debugPrint('❌ Failed to initialize session: $e');
  }

  /// ================= PUSHER =================
  try {
    await PusherService().init(); // ✅ initialize once globally
    debugPrint('✅ Pusher initialized');
  } catch (e) {
    debugPrint('❌ Failed to initialize Pusher: $e');
  }

  /// ================= ONESIGNAL =================
  try {
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    OneSignal.initialize("4d540e2e-9f48-42f9-91ed-c4c7f8cbc889");

    // Request permission (optional but recommended)
    OneSignal.Notifications.requestPermission(true);

    // ================= FOREGROUND =================
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      final notification = event.notification;

      debugPrint("\n========== NOTIFICATION RECEIVED ==========");
      debugPrint("Title: ${notification.title}");
      debugPrint("Body: ${notification.body}");
      debugPrint("Data: ${jsonEncode(notification.additionalData)}");

      event.preventDefault();
      event.notification.display();
    });

    // ================= CLICK =================
    OneSignal.Notifications.addClickListener((event) {
      final notification = event.notification;

      debugPrint("\n========== NOTIFICATION CLICKED ==========");
      debugPrint("Data: ${jsonEncode(notification.additionalData)}");

      _handleNotificationNavigation(notification.additionalData);
    });

    // Set external user ID if logged in
    if (userSession.memberId != null && userSession.memberId!.isNotEmpty) {
      final memberId = userSession.memberId!;
      OneSignal.login(memberId);
      debugPrint('✅ OneSignal user ID set: $memberId');

      // Refresh device token on backend
      _refreshDeviceToken(memberId);
    }

    debugPrint('✅ OneSignal initialized');
  } catch (e) {
    debugPrint('❌ Failed to initialize OneSignal: $e');
  }

  runApp(MyApp(languageCode: savedLanguage));
}

/// ✅ Refresh device token on backend (OneSignal Player ID)
Future<void> _refreshDeviceToken(String memberId) async {
  try {
    final pushSub = OneSignal.User.pushSubscription;
    final playerId = pushSub.id;

    if (playerId != null && playerId.isNotEmpty) {
      debugPrint("🆔 Refreshing OneSignal Player ID: $playerId");
      
      await AuthUser().callApi(
        method: "POST",
        api: "/user/add_device",
        requireAuth: true,
        data: {
          "device_type": Platform.isIOS ? "ios" : "android",
          "device_token": playerId,
        },
      );
      debugPrint("✅ Device token refreshed on backend");
    }
  } catch (e) {
    debugPrint("⚠️ Failed to refresh device token: $e");
  }
}

////////////////////////////////////////////////////////////
/// ✅ NAVIGATION HANDLER (AUTH VERSION)
////////////////////////////////////////////////////////////
Future<void> _handleNotificationNavigation(Map<String, dynamic>? data) async {
  if (data == null) return;

  final screen = data["screen"];
  final channelId = data["channel_id"];

  if (screen == "Message" && channelId != null) {
    debugPrint("🔵 Calling conversation_group using AuthUser...");

    try {
      // Make sure session is still valid
      if (userSession.memberId == null || userSession.memberId!.isEmpty) {
        debugPrint("❌ No valid session - redirecting to login");
        navigatorKey.currentState?.pushReplacementNamed('/login');
        return;
      }

      final authUser = AuthUser();

      final apiResponse = await authUser.callApi(
        method: "GET",
        api: "/user/conversation_group",
        extraQuery: {"page": "1"},
      );

      debugPrint("🔥 FULL API RESPONSE:");
      debugPrint(jsonEncode(apiResponse));

      if (apiResponse == null ||
          apiResponse["response"] == null ||
          apiResponse["response"]["all_conversation"] == null) {
        debugPrint("❌ all_conversation list missing");
        return;
      }

      final List conversations = apiResponse["response"]["all_conversation"];

      Map<String, dynamic>? matched;

      for (var c in conversations) {
        if (c["chatroom_id"].toString() == channelId.toString()) {
          matched = c;
          break;
        }
      }

      if (matched == null) {
        debugPrint("❌ Chatroom not found in API");
        return;
      }

      // 🔥 Extract correct user (NOT current user)
      final List users = matched["users"];

      Map<String, dynamic>? otherUser;

      for (var u in users) {
        if (u["member_id"].toString() != userSession.memberId.toString()) {
          otherUser = u;
          break;
        }
      }

      final name = otherUser?["name"] ?? "";
      final profileUrl = otherUser?["avatar"] ?? "";
      final projectName = matched["project_name"] ?? "";

      debugPrint("✅ Chat Found → $name");

      Future.delayed(const Duration(milliseconds: 500), () {
        navigatorKey.currentState?.push(
          smoothRoute(
            ChatScreen(
              chatroomId: channelId,
              name: name,
              profileUrl: profileUrl,
              myUserId: userSession.memberId ?? "",
              projectName: projectName,
            ),
          ),
        );
      });
    } catch (e) {
      debugPrint("❌ Error handling message navigation: $e");
    }
  } else if (screen == "OfferDetails") {
    final contractId = data["contract_id"]?.toString();
    final projectId = data["project_id"]?.toString();

    if (contractId != null && projectId != null) {
      debugPrint("🔵 Navigating to OfferDetails for Contract ID: $contractId");

      // Create a dummy OfferModel since the page requires it
      // The page will load the full details from API using the contractId (offerId)
      final dummyOffer = OfferModel(
        offerId: contractId,
        projectId: projectId,
        projectTitle: "", // Will be loaded by the page
        contractAmount: 0,
        isHourly: false,
        status: OfferStatus.pending,
        contractDate: "",
        isContractEnded: false,
      );

      Future.delayed(const Duration(milliseconds: 500), () {
        navigatorKey.currentState?.push(
          smoothRoute(OfferDetails(offer: dummyOffer)),
        );
      });
    }
  } else if (screen == "ContractDetails") {
    final contractId = data["contract_id"]?.toString();
    final isHourly = data["is_hourly"] == "1" || data["is_hourly"] == true;

    if (contractId != null) {
      Future.delayed(const Duration(milliseconds: 500), () async {
        final prefs = await SharedPreferences.getInstance();
        final memberType = prefs.getString("member_type") ?? "";

        if (memberType == "F") {
          // Freelancer side
          debugPrint("🔵 Navigating to MilestoneContract for Freelancer. ID: $contractId");
          navigatorKey.currentState?.push(
            smoothRoute(MilestoneContract(
              contractId: contractId,
              contractName: "Contract #$contractId",
              isHourly: isHourly,
            )),
          );
        } else {
          // Employer side (default)
          debugPrint("🔵 Navigating to OfferDetailEmployer for Employer. ID: $contractId");
          navigatorKey.currentState?.push(
            smoothRoute(OfferDetailEmployer(contractId: contractId)),
          );
        }
      });
    }
  }
}

////////////////////////////////////////////////////////////
/// ✅ APP ROOT (Now Stateful for Language Changes)
////////////////////////////////////////////////////////////
class MyApp extends StatefulWidget {
  final String languageCode;

  const MyApp({
    super.key,
    this.languageCode = "en",
  });

  // ✅ This allows changing language from anywhere in the app
  static void setLocale(BuildContext context, Locale newLocale) {
    final state = context.findAncestorStateOfType<_MyAppState>();
    state?.changeLocale(newLocale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = Locale(widget.languageCode);

    // Optional: Listen to language changes from TranslationService
    _listenToLanguageChanges();
  }

  void _listenToLanguageChanges() {
    // You can implement a StreamController in TranslationService if needed
    // For now, language changes are handled via setLocale
  }

  void changeLocale(Locale locale) async {
    // Update TranslationService
    await TranslationService.setLanguage(locale.languageCode);

    setState(() {
      _locale = locale;
    });

    // Optional: Show confirmation message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('language_changed', fallback: 'Language changed')),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      navigatorObservers: [routeObserver],
      debugShowCheckedModeBanner: false,
      title: 'Upwrkz',
      theme: AppTheme.lightTheme,

      // ✅ Language Configuration
      locale: _locale,
      supportedLocales: const [
        Locale('en'), // English
        Locale('fr'), // French
        Locale('es'), // Spanish
        Locale('de'), // German
        Locale('ar'), // Arabic
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // ✅ RTL Support for Arabic (uncomment if needed)
      builder: (context, child) {
        final locale = Localizations.localeOf(context);
        return Directionality(
          textDirection: locale.languageCode == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child!,
        );
      },

      home: const SplashScreen(),
    );
  }
}

////////////////////////////////////////////////////////////
/// ✅ Language Helper Class
////////////////////////////////////////////////////////////
class LanguageHelper {
  static const Map<String, String> languageMap = {
    "en": "English",
    "fr": "Français",
    "es": "Español",
    "de": "Deutsch",
    "ar": "العربية",
  };

  static const Map<String, String> languageFlags = {
    "en": "🇺🇸",
    "fr": "🇫🇷",
    "es": "🇪🇸",
    "de": "🇩🇪",
    "ar": "🇸🇦",
  };

  static String getLanguageName(String? code) {
    if (code == null) return "English";
    return languageMap[code] ?? "English";
  }

  static String getLanguageFlag(String? code) {
    if (code == null) return "🇺🇸";
    return languageFlags[code] ?? "🇺🇸";
  }

  static String getLanguageCode(String languageName) {
    return languageMap.entries
        .firstWhere(
          (entry) => entry.value == languageName,
      orElse: () => const MapEntry("en", "English"),
    )
        .key;
  }

  static List<Map<String, String>> getAvailableLanguages() {
    return languageMap.entries.map((entry) {
      return {
        'code': entry.key,
        'name': entry.value,
        'flag': languageFlags[entry.key] ?? '🌐',
      };
    }).toList();
  }
}