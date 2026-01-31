import 'dart:async';

class ChatActiveHelper {
  static String? activeRoomId;

  static final StreamController<Map<String, dynamic>> _controller =
  StreamController.broadcast();

  static Stream<Map<String, dynamic>> get stream => _controller.stream;

  static void push(Map<String, dynamic> data) {
    _controller.add(data);
  }
}
