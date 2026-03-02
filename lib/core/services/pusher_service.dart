import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import '../../Utils/auth_user.dart';
import '../session/session.dart';

class PusherService {
  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal();

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();

  bool _initialized = false;
  final Set<String> _subscribedChannels = {};
  bool _isSubscribing = false; // Add this flag

  Future<void> init() async {
    if (_initialized) {
      debugPrint("⚠️ Pusher already initialized");
      return;
    }

    await _pusher.init(
      apiKey: "12e85646f71c57acb78a",
      cluster: "ap2",
      logToConsole: true,
      onAuthorizer: (channelName, socketId, options) async {
        debugPrint("\n========== AUTHORIZER CALLED ==========");
        debugPrint("Channel: $channelName");
        debugPrint("Socket ID: $socketId");

        try {
          final memberId = userSession.memberId;
          debugPrint("Session Member ID: $memberId");

          if (memberId == null || memberId.isEmpty) {
            debugPrint("❌ Member ID missing");
            return {};
          }

          final tokenJson = {
            "member_id": memberId,
            "user_info": {
              "originatesoft_lang": "en",
              "user_id": memberId,
              "name": userSession.name ?? "",
            }
          };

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

          debugPrint("📥 RAW AUTH RESPONSE: $response");
          if (response == null) return {};

          final result = {
            "auth": response["auth"],
            "channel_data": response["channel_data"] is String
                ? response["channel_data"]
                : jsonEncode(response["channel_data"]),
          };

          return result;
        } catch (e) {
          debugPrint("❌ Authorizer error: $e");
          return {};
        }
      },

      onConnectionStateChange: (current, previous) {
        debugPrint("🟢 CONNECTION: $previous → $current");
        debugPrint("Socket ID: ${_pusher.getSocketId()}");
      },

      onError: (message, code, exception) {
        debugPrint("❌ PUSHER ERROR: $message | Code: $code");
        debugPrint("Exception: $exception");
      },
    );

    await _pusher.connect();
    _initialized = true;
  }

  Future<void> subscribe({
    required String channelName,
    required Function(Map<String, dynamic>) onEvent,
  }) async {
    // Check if already subscribed
    if (_subscribedChannels.contains(channelName)) {
      debugPrint("⚠️ Already subscribed to $channelName — skipping");
      return;
    }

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

    _subscribedChannels.add(channelName);
  }

  Future<void> subscribePresence({
    required String channelName,
    Function(Map<String, dynamic>)? onEvent,
    void Function(PusherMember member)? onMemberAdded,
    void Function(PusherMember member)? onMemberRemoved,
    void Function(Set<PusherMember> members)? onSubscriptionSucceeded,
  }) async {
    debugPrint("\n=========== SUBSCRIBING TO PRESENCE ===========");
    debugPrint("Channel Name: $channelName");

    // ✅ FIX: Check if already subscribed or subscribing
    if (_subscribedChannels.contains(channelName)) {
      debugPrint("⚠️ Already subscribed to $channelName — skipping");
      return;
    }

    if (_isSubscribing) {
      debugPrint("⚠️ Already subscribing to a channel — skipping");
      return;
    }

    _isSubscribing = true;

    await waitForConnection();

    await _pusher.subscribe(
      channelName: channelName,
      onEvent: (event) {
        debugPrint("📡 RAW EVENT RECEIVED:");
        debugPrint("Event Name: ${event.eventName}");
        debugPrint("Event Data: ${event.data}");

        if (event.data == null || onEvent == null) return;

        try {
          final data = event.data is String
              ? jsonDecode(event.data!)
              : Map<String, dynamic>.from(event.data);

          onEvent(data);
        } catch (e) {
          debugPrint("❌ Presence parse error: $e");
        }
      },
      onMemberAdded: (member) {
        debugPrint("➕ MEMBER ADDED: ${member.userId}");
        onMemberAdded?.call(member);
      },
      onMemberRemoved: (member) {
        debugPrint("➖ MEMBER REMOVED: ${member.userId}");
        onMemberRemoved?.call(member);
      },
      onSubscriptionSucceeded: (channel) {
        debugPrint("✅ SUBSCRIPTION SUCCEEDED");
        debugPrint("Channel Name: ${channel.name}");
        debugPrint("Members Count: ${channel.members.length}");

        // ✅ Add to subscribed channels
        _subscribedChannels.add(channelName);
        _isSubscribing = false;

        final members = channel.members.values.toSet();

        for (var m in members) {
          debugPrint("👤 Member → ${m.userId}");
        }

        onSubscriptionSucceeded?.call(members);
      },
    );

    debugPrint("==============================================\n");
  }

  Future<void> unsubscribe(String channelName) async {
    await _pusher.unsubscribe(channelName: channelName);
    _subscribedChannels.remove(channelName);
  }

  Future<void> waitForConnection() async {
    int attempts = 0;
    while (_pusher.connectionState != "CONNECTED" && attempts < 50) {
      await Future.delayed(const Duration(milliseconds: 200));
      attempts++;
    }
  }
}