import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/chatboat/chat_list_item.dart';
import 'chat_screen.dart';

  class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
  }
class _ChatListScreenState extends State<ChatListScreen> {

  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Messages',
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),

      body: ListView(
        children: [
          const SizedBox(height: 10),
          ChatListItem(
            name: "Sophia Patel",
            lastMessage: "Okay sounds good",
            time: "18:14",
            profileUrl: "https://i.pravatar.cc/150?img=47",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Sophia Patel", profileUrl: "https://i.pravatar.cc/150?img=47"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Ethan Wilson",
            lastMessage: "Thanks, talk soon!",
            time: "17:20",
            profileUrl: "https://i.pravatar.cc/150?img=12",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Ethan Wilson", profileUrl: "https://i.pravatar.cc/150?img=12"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Sophia Patel",
            lastMessage: "Okay sounds good",
            time: "18:14",
            profileUrl: "https://i.pravatar.cc/150?img=47",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Sophia Patel", profileUrl: "https://i.pravatar.cc/150?img=47"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Ethan Wilson",
            lastMessage: "Thanks, talk soon!",
            time: "17:20",
            profileUrl: "https://i.pravatar.cc/150?img=12",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Ethan Wilson", profileUrl: "https://i.pravatar.cc/150?img=12"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Sophia Patel",
            lastMessage: "Okay sounds good",
            time: "18:14",
            profileUrl: "https://i.pravatar.cc/150?img=47",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Sophia Patel", profileUrl: "https://i.pravatar.cc/150?img=47"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Ethan Wilson",
            lastMessage: "Thanks, talk soon!",
            time: "17:20",
            profileUrl: "https://i.pravatar.cc/150?img=12",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Ethan Wilson", profileUrl: "https://i.pravatar.cc/150?img=12"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Sophia Patel",
            lastMessage: "Okay sounds good",
            time: "18:14",
            profileUrl: "https://i.pravatar.cc/150?img=47",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Sophia Patel", profileUrl: "https://i.pravatar.cc/150?img=47"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Ethan Wilson",
            lastMessage: "Thanks, talk soon!",
            time: "17:20",
            profileUrl: "https://i.pravatar.cc/150?img=12",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Ethan Wilson", profileUrl: "https://i.pravatar.cc/150?img=12"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Sophia Patel",
            lastMessage: "Okay sounds good",
            time: "18:14",
            profileUrl: "https://i.pravatar.cc/150?img=47",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Sophia Patel", profileUrl: "https://i.pravatar.cc/150?img=47"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Ethan Wilson",
            lastMessage: "Thanks, talk soon!",
            time: "17:20",
            profileUrl: "https://i.pravatar.cc/150?img=12",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Ethan Wilson", profileUrl: "https://i.pravatar.cc/150?img=12"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Sophia Patel",
            lastMessage: "Okay sounds good",
            time: "18:14",
            profileUrl: "https://i.pravatar.cc/150?img=47",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Sophia Patel", profileUrl: "https://i.pravatar.cc/150?img=47"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Ethan Wilson",
            lastMessage: "Thanks, talk soon!",
            time: "17:20",
            profileUrl: "https://i.pravatar.cc/150?img=12",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Ethan Wilson", profileUrl: "https://i.pravatar.cc/150?img=12"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Sophia Patel",
            lastMessage: "Okay sounds good",
            time: "18:14",
            profileUrl: "https://i.pravatar.cc/150?img=47",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Sophia Patel", profileUrl: "https://i.pravatar.cc/150?img=47"),
                ),
              );
            },
          ),
          ChatListItem(
            name: "Ethan Wilson",
            lastMessage: "Thanks, talk soon!",
            time: "17:20",
            profileUrl: "https://i.pravatar.cc/150?img=12",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(name: "Ethan Wilson", profileUrl: "https://i.pravatar.cc/150?img=12"),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) {
          setState(() => selectedIndex = index);
        },
      ),
    );
  }
}
