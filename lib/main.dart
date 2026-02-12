import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import 'Utils/auth_user.dart';
import 'core/session/session.dart';
import 'core/theme/theme.dart';
import 'features/chatboat/services/pusher_service.dart';
import 'features/introduction/presentation/pages/splash_screen.dart';
import 'features/chatboat/presentation/pages/chat_screen.dart';
import 'core/api_config.dart';

/// ✅ Global Navigator Key
final GlobalKey<NavigatorState> navigatorKey =
GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// ================= P U S H E R =================
  final pusherService = PusherService();

  await pusherService.init(
    apiKey: "YOUR_PUSHER_KEY",
    cluster: "YOUR_PUSHER_CLUSTER",
  );

  await pusherService.connect();

  /// ================= O N E S I G N A L =================
  OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
  OneSignal.initialize("4d540e2e-9f48-42f9-91ed-c4c7f8cbc889");

  // ================= FOREGROUND =================
  OneSignal.Notifications.addForegroundWillDisplayListener((event) {
    final notification = event.notification;

    print("\n========== NOTIFICATION RECEIVED ==========");
    print("Title: ${notification.title}");
    print("Body: ${notification.body}");
    print("Data: ${jsonEncode(notification.additionalData)}");

    event.preventDefault();
    event.notification.display();
  });

  // ================= CLICK =================
  OneSignal.Notifications.addClickListener((event) {
    final notification = event.notification;

    print("\n========== NOTIFICATION CLICKED ==========");
    print("Data: ${jsonEncode(notification.additionalData)}");

    _handleNotificationNavigation(notification.additionalData);
  });

  runApp(const MyApp());
}

////////////////////////////////////////////////////////////
/// ✅ NAVIGATION HANDLER (AUTH VERSION)
////////////////////////////////////////////////////////////
Future<void> _handleNotificationNavigation(
    Map<String, dynamic>? data) async {
  if (data == null) return;

  final screen = data["screen"];
  final channelId = data["channel_id"];

  if (screen == "Message" && channelId != null) {
    print("🔵 Calling conversation_group using AuthUser...");

    try {
      final authUser = AuthUser();

      final apiResponse = await authUser.callApi(
        method: "GET",
        api: "/user/conversation_group",
        extraQuery: {"page": "1"},
      );

      print("🔥 FULL API RESPONSE:");
      print(jsonEncode(apiResponse));

      if (apiResponse == null ||
          apiResponse["response"] == null ||
          apiResponse["response"]["all_conversation"] == null) {
        print("❌ all_conversation list missing");
        return;
      }

      final List conversations =
      apiResponse["response"]["all_conversation"];

      Map<String, dynamic>? matched;

      for (var c in conversations) {
        if (c["chatroom_id"].toString() ==
            channelId.toString()) {
          matched = c;
          break;
        }
      }

      if (matched == null) {
        print("❌ Chatroom not found in API");
        return;
      }

      // 🔥 Extract correct user (NOT current user)
      final List users = matched["users"];

      Map<String, dynamic>? otherUser;

      for (var u in users) {
        if (u["member_id"].toString() !=
            userSession.memberId.toString()) {
          otherUser = u;
          break;
        }
      }

      final name = otherUser?["name"] ?? "";
      final profileUrl = otherUser?["avatar"] ?? "";
      final projectName = matched["project_name"] ?? "";

      print("✅ Chat Found → $name");

      Future.delayed(const Duration(milliseconds: 500), () {
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => ChatScreen(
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
      print("❌ Navigation Error: $e");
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