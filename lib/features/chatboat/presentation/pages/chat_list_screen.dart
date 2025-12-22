import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';

import '../../../../core/widgets/chatboat/chat_list_item.dart';
import '../../data/models/conversation_model.dart';
import '../../services/conversation_service.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  int selectedIndex = 0;

  final String myUserId = "1"; // logged in user ID

  List<Conversation> conversations = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadConversations();
  }

  Future<void> loadConversations() async {
    try {
      final list = await ConversationService.fetchConversations(myUserId);
      setState(() {
        conversations = list;
        loading = false;
      });
    } catch (e) {
      print("Error loading conversations: $e");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white, // 👈 back arrow color
        ),
        title: const Text(
          "Messages",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.only(top: 10),
        itemCount: conversations.length,
        itemBuilder: (context, index) {
          final c = conversations[index];
          print("Chatroom: ${c.chatroomId}");
          return ChatListItem(
            name: c.otherUserName,
            lastMessage: c.lastMessage,
            time: DateFormatter.formatDateTime(c.lastMessageTime),
            profileUrl: c.otherUserLogo,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    name: c.otherUserName,
                    profileUrl: c.otherUserLogo,
                    chatroomId: c.chatroomId,     // IMPORTANT
                    myUserId: myUserId,
                  ),

                ),
              );
              print("Opening chatroom: ${c.chatroomId}");
            },
          );
        },
      ),

      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: buildNavItems(),
        onItemSelected: (index) {
          setState(() => selectedIndex = index);
        },
      ),
    );
  }
}
