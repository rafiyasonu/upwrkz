// import 'dart:convert';
// import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
//
// class PusherService {
//   static final PusherService _instance = PusherService._internal();
//   factory PusherService() => _instance;
//   PusherService._internal();
//
//   final PusherChannelsFlutter pusher =
//   PusherChannelsFlutter.getInstance();
//
//   bool _initialized = false;
//
//   Future<void> init() async {
//     if (_initialized) return;
//
//     await pusher.init(
//       apiKey: "12e85646f71c57acb78a",
//       cluster: "ap2",
//     );
//
//     await pusher.connect();
//     _initialized = true;
//   }
// }
