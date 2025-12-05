// ChatInput widget
import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/chatboat/chat_bubble.dart';
import '../../../../core/widgets/chatboat/chat_input_field.dart';
import '../../data/models/chat_message_model.dart';

class ChatInput extends StatelessWidget {
  final Function(String) onSend;
  const ChatInput({super.key, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: "Write your message...",
                filled: true,
                fillColor: AppColors.secondary,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: () {
              if (controller.text.trim().isNotEmpty) {
                onSend(controller.text.trim());
                controller.clear();
              }
            },
            child: CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.send, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String name;
  final String profileUrl;

  const ChatScreen({super.key, required this.name, required this.profileUrl});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  final List<ChatMessage> messages = [
    ChatMessage(
      id: "1",
      senderId: "me",
      receiverId: "user1",
      message: "Hey there! How’s everything going?",
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      isMe: true,
    ),
    ChatMessage(
      id: "2",
      senderId: "user1",
      receiverId: "me",
      message: "All good! Just finishing up some work.",
      timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
      isMe: false,
    ),
    ChatMessage(
      id: "3",
      senderId: "me",
      receiverId: "user1",
      message: "Nice! Let me know when you're free.",
      timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
      isMe: true,
    ),
    ChatMessage(
      id: "2",
      senderId: "user1",
      receiverId: "me",
      message: "All good! Just finishing up some work.",
      timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
      isMe: false,
    ),
  ];

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add(
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          senderId: "me",
          receiverId: "user1",
          message: text,
          timestamp: DateTime.now(),
          isMe: true,
        ),
      );
    });

    _controller.clear();
  }

  void _attachFile() {
    // You can implement file picker later
    debugPrint("Attachment Clicked");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        titleSpacing: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(widget.profileUrl),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 2),
                const Text("Online", style: TextStyle(fontSize: 12, color: Colors.white)),
              ],
            )
          ],
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return ChatBubble(message: messages[index]);
              },
            ),
          ),

          ChatInputField(
            controller: _controller,
            onSend: _sendMessage,
            onAttach: _attachFile,
          ),
        ],
      ),
    );
  }
}