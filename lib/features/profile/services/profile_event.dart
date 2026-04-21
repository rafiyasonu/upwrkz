// lib/core/services/profile_event_bus.dart
import 'dart:async';

class ProfileEventBus {
  static final ProfileEventBus _instance = ProfileEventBus._internal();
  factory ProfileEventBus() => _instance;
  ProfileEventBus._internal();

  final _controller = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get onProfileUpdated => _controller.stream;

  void emitProfileUpdate(Map<String, dynamic> profileData) {
    _controller.add(profileData);
  }

  void dispose() {
    _controller.close();
  }
}