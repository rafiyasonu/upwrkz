import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Utils/auth_user.dart';
import 'core/routes/smooth_route.dart';
import 'core/services/pusher_service.dart';
import 'core/session/session.dart';
import 'core/theme/theme.dart';
import 'features/introduction/presentation/pages/splash_screen.dart';
import 'features/chatboat/presentation/pages/chat_screen.dart';

/// ✅ Global Navigator Key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// ================= SESSION INITIALIZATION =================
  try {
    // Initialize SharedPreferences
    await SharedPreferences.getInstance();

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
      OneSignal.login(userSession.memberId!);
      debugPrint('✅ OneSignal user ID set: ${userSession.memberId}');
    }

    debugPrint('✅ OneSignal initialized');
  } catch (e) {
    debugPrint('❌ Failed to initialize OneSignal: $e');
  }

  runApp(const MyApp());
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
      debugPrint("❌ Navigation Error: $e");
    }
  }
}

////////////////////////////////////////////////////////////
/// ✅ APP ROOT
////////////////////////////////////////////////////////////
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Upwrkz',
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
