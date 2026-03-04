import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class PusherService {
  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal();

  final PusherChannelsFlutter _pusher =
  PusherChannelsFlutter.getInstance();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) {
      debugPrint("⚠️ Pusher already initialized");
      return;
    }

    await _pusher.init(
      apiKey: "12e85646f71c57acb78a",
      cluster: "ap2",
      onConnectionStateChange: (current, previous) {
        debugPrint("🟢 Pusher: $previous → $current");
      },
      onError: (message, code, exception) {
        debugPrint("❌ Pusher error: $message");
      },
    );

    await _pusher.connect();

    _initialized = true;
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
}