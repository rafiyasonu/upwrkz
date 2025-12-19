import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/chatboat/chat_bubble.dart';
import '../../../../core/widgets/chatboat/chat_input_field.dart';

import '../../data/models/chat_message_model.dart';
import '../../services/pusher_service.dart';

class ChatScreen extends StatefulWidget {
  final String name;
  final String profileUrl;
  final String chatroomId;     // now correct
  final String myUserId;

  const ChatScreen({
    super.key,
    required this.name,
    required this.profileUrl,
    required this.chatroomId,
    required this.myUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ChatMessage> messages = [];

  // ---------------- FETCH MESSAGES ---------------- //
  Future<void> loadMessages() async {
    final uri = Uri.parse(
      "https://upwrkz.com/app/user/message_list",
    ).replace(
      queryParameters: {
        "originatesoft_lang": "en",
        "member_id": widget.myUserId,
        "chatroom": widget.chatroomId,
        "page": "1",
      },
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      debugPrint("❌ Failed to load messages");
      return;
    }

    final body = jsonDecode(response.body);

    final List list =
        body["response"]["data"]["all_mesages"] ?? [];

    messages = list
        .map((json) => ChatMessage.fromApi(json, widget.myUserId))
        .toList();

    // API sends newest first → reverse
    messages = messages.reversed.toList();

    setState(() {});
    scrollToBottom();
  }

  @override
  void initState() {
    super.initState();
    loadMessages();
    initPusherAndSubscribe();
  }

  Future<void> initPusherAndSubscribe() async {
    print("🔌 Initializing Pusher...");

    // WAIT for pusher connection
    await PusherService.initPusher(
      "12e85646f71c57acb78a",
      "ap2",
    );

    print("🔌 Pusher initialized, now subscribing...");

    // Now subscribe safely
    await PusherService().subscribeToConversation(
      widget.chatroomId,
          (payload) {
        print("🔥 Real-time message: $payload");

        setState(() {
          messages.add(ChatMessage.fromApi(payload, widget.myUserId));
        });

        scrollToBottom();
      },
    );
  }



  @override
  void dispose() {
    // PusherService().unsubscribeFromConversation(widget.chatroomId);
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------- SEND MESSAGE ---------------- //
  void sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final temp = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: widget.myUserId,
      message: text,
      timestamp: DateTime.now(),
      isMe: true,
      attachmentUrl: null,
    );

    setState(() => messages.add(temp));
    scrollToBottom();

    _controller.clear();

    final url = Uri.parse("https://flance.scriptlisting.com/app/send_message.php");

    try {
      await http.post(
        url,
        body: {
          "chatroom": widget.chatroomId,
          "sender_id": widget.myUserId,
          "message": text,
        },
      );
    } catch (e) {
      debugPrint("Send error: $e");
    }
  }

  // ---------------- Scroll to bottom ---------------- //
  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(backgroundImage: NetworkImage(widget.profileUrl)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                const Text("Online",
                    style: TextStyle(fontSize: 12, color: Colors.white)),
              ],
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: messages.length,
              itemBuilder: (context, index) => ChatBubble(message: messages[index]),
            ),
          ),

          ChatInputField(
            controller: _controller,
            onSend: sendMessage,
            onAttach: () => debugPrint("Attachment clicked"),
          ),
        ],
      ),
    );
  }
}
