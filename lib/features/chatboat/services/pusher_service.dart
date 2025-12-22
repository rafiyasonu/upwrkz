import 'dart:convert';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class PusherService {
  static final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();
  PusherChannel? channel;
  static bool isInitialized = false;

  static Future<void> initPusher(String appKey, String cluster) async {
    await _pusher.init(
      apiKey: appKey,
      cluster: cluster,
      onEvent: (event) {
        print("📡 Global Event: ${event.eventName} => ${event.data}");
      },
      onSubscriptionSucceeded: (channelName, data) {
        print("✅ Subscribed to $channelName");
      },
      onConnectionStateChange: (currentState, previousState) {
        print("🔗 Pusher state: $currentState");
      },
      onError: (message, code, exception) {
        print("❌ Pusher Error: $message");
      },
    );

    await _pusher.connect();
  }

  Future<void> subscribeToConversation(
      String chatroomId,
      void Function(dynamic) onMessage,
      ) async {

    // chatroomId MUST be "channel_room_222"
    final channelName = chatroomId;

    print("📡 Subscribing to $channelName");

    channel = await _pusher.subscribe(
      channelName: channelName,
      onEvent: (event) {
        print("📡 EVENT RECEIVED → ${event.eventName}");
        print("📥 RAW DATA → ${event.data}");

        if (event.eventName == "new_message" ||
            event.eventName == "post_message") {

          if (event.data is String) {
            final parsed = safeJsonDecode(event.data);
            if (parsed != null) {
              onMessage(parsed);
            }
          } else if (event.data is Map<String, dynamic>) {
            onMessage(event.data);
          }
        }
      },
      onSubscriptionSucceeded: (data) {
        print("✅ SUBSCRIBED SUCCESSFULLY → $channelName");
      },
      onSubscriptionError: (message, error) {
        print("❌ SUBSCRIPTION ERROR → $message");
      },
    );
  }


  Future<void> unsubscribeFromConversation(String chatroomId) async {
    final channelName = "$chatroomId";
    await _pusher.unsubscribe(channelName: channelName);
  }
}
Map<String, dynamic>? safeJsonDecode(String raw) {
  try {
    // 1️⃣ Extract JSON object only
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start == -1 || end == -1) return null;

    String jsonString = raw.substring(start, end + 1);

    // 2️⃣ Remove trailing commas
    jsonString = jsonString.replaceAll(RegExp(r',\s*}'), '}');
    jsonString = jsonString.replaceAll(RegExp(r',\s*]'), ']');

    return jsonDecode(jsonString);
  } catch (e) {
    print("❌ safeJsonDecode failed: $e");
    return null;
  }
}
