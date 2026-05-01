import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../session/session.dart';
import '../../Utils/auth_user.dart';

class PusherService {
  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal();

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) {
      debugPrint("⚠️ Pusher already initialized");
      return;
    }

    try {
      await _pusher.init(
        apiKey: "12e85646f71c57acb78a",
        cluster: "ap2",
        onConnectionStateChange: (current, previous) {
          debugPrint("🟢 Pusher: $previous → $current");
        },
        onError: (message, code, exception) {
          debugPrint("❌ Pusher error: $message");
        },
        onAuthorizer: _onAuthorizer,
        onMemberAdded: (channelName, member) {
          debugPrint("👥 [Presence] Member Joined: ${member.userInfo} on $channelName");
        },
        onMemberRemoved: (channelName, member) {
          debugPrint("👥 [Presence] Member Left: ${member.userInfo} on $channelName");
        },
        onSubscriptionSucceeded: (channelName, data) {
          debugPrint("✅ Subscribed to $channelName");
          if (channelName.startsWith("presence-")) {
            debugPrint("👥 [Presence] Initial Members on $channelName: $data");
          }
        },
      );

      await _pusher.connect();
      _initialized = true;

      // Automatically subscribe to presence channel if logged in
      if (userSession.memberId != null) {
        subscribeToPresence("presence-online");
      }
    } catch (e) {
      debugPrint("❌ Pusher Service Init Error: $e");
    }
  }

  Future<dynamic> _onAuthorizer(String channelName, String socketId, dynamic options) async {
    debugPrint("🔐 Authorizing Channel: $channelName");
    final memberId = userSession.memberId;
    if (memberId == null) {
      debugPrint("⚠️ No member ID found for authorization");
      return null;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      
      final userInfo = {
        "originatesoft_lang": "en",
        "user_id": memberId,
        "name": userSession.name ?? prefs.getString("profile_name") ?? "",
        "email": userSession.email ?? "",
        "gender": "",
        "logo": prefs.getString("logo") ?? "",
      };

      final tokenJson = {"member_id": memberId, "user_info": userInfo};
      final tokenData = base64Encode(utf8.encode(jsonEncode(tokenJson)));

      final response = await AuthUser().callApi(
        method: "POST",
        api: "/user/pusher/auth",
        requireAuth: true,
        data: {
          "channel_name": channelName,
          "socket_id": socketId,
          "tokendata": tokenData,
        },
      );

      return response;
    } catch (e) {
      debugPrint("❌ Pusher Authorizer Error: $e");
      return null;
    }
  }

  // ===========================
  // ✅ OLD METHOD (UNCHANGED)
  // ===========================
  Future<void> subscribe({
    required String channelName,
    required Function(Map<String, dynamic>) onEvent,
  }) async {
    await _pusher.subscribe(
      channelName: channelName,
      onEvent: (event) {
        if (event.data == null) return;

        try {
          final data = event.data is String
              ? jsonDecode(event.data!)
              : Map<String, dynamic>.from(event.data);

          onEvent(data);
        } catch (e) {
          debugPrint("❌ Parse error: $e");
        }
      },
    );
  }

  Future<void> unsubscribe(String channelName) async {
    await _pusher.unsubscribe(channelName: channelName);
  }

  Future<void> subscribeToPresence(String channelName) async {
    try {
      await _pusher.subscribe(channelName: channelName);
      debugPrint("📡 Subscribed to presence channel: $channelName");
    } catch (e) {
      debugPrint("❌ Presence subscription error: $e");
    }
  }
}
