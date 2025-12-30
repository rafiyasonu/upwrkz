import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/session/session.dart';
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
  String? myUserId;
  List<Conversation> conversations = [];
  bool loading = true;

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();

  bool _pusherInitialized = false;
  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _loadUserId();
    await loadConversations();
    await _initPusher();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    myUserId = prefs.getString("member_id");
  }

  Future<void> loadConversations() async {
    if (myUserId == null) return;

    final list = await ConversationService.fetchConversations(myUserId!);

    setState(() {
      conversations = list;
      loading = false;
    });
  }

  // 🔥 PUSHER FOR CHAT LIST
  Future<void> _initPusher() async {
    if (_pusherInitialized) return;

    await _pusher.init(apiKey: "12e85646f71c57acb78a", cluster: "ap2");

    await _pusher.connect();
    _pusherInitialized = true;

    for (final convo in conversations) {
      _pusher.subscribe(
        channelName: convo.chatroomId,
        onEvent: (event) {
          if (event.data == null) return;

          final data = jsonDecode(event.data!);

          // ❌ Ignore my own messages
          if (data["senderid"].toString() == myUserId) return;

          _handleIncomingMessage(data);
        },
      );
    }
  }

  void _handleIncomingMessage(Map<String, dynamic> data) {
    final roomId = data["roomid"];
    final text = data["message"] ?? "";
    final time = data["created_datetime"];

    final index = conversations.indexWhere((c) => c.chatroomId == roomId);

    if (index == -1) return;

    setState(() {
      final convo = conversations[index];

      convo.lastMessage = text;
      convo.lastMessageTime = time;
      convo.unreadCount += 1;
      convo.hasUnread = true;

      conversations.removeAt(index);
      conversations.insert(0, convo); // move to top
    });
  }

  @override
  void dispose() {
    for (final convo in conversations) {
      _pusher.unsubscribe(channelName: convo.chatroomId);
    }
    _pusher.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text("Messages", style: TextStyle(color: Colors.white)),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: conversations.length,
              itemBuilder: (context, index) {
                final c = conversations[index];

                return ChatListItem(
                  name: c.otherUserName,
                  profileUrl: c.otherUserLogo,
                  lastMessage: c.lastMessage,
                  time: DateFormatter.formatDateTime(c.lastMessageTime),
                  unreadCount: c.unreadCount,
                  hasUnread: c.hasUnread,
                  onTap: () async {
                    setState(() {
                      c.unreadCount = 0;
                      c.hasUnread = false;
                    });

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          name: c.otherUserName,
                          profileUrl: c.otherUserLogo,
                          chatroomId: c.chatroomId,
                          myUserId: myUserId!,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
