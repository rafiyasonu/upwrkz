import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/services/pusher_service.dart'; // ✅ Import global pusher service
import '../../../../core/widgets/chatboat/chat_list_item.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../active_chat_tracker.dart';
import '../../data/models/conversation_model.dart';
import '../../services/conversation_service.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  final PusherService _pusherService = PusherService(); // ✅ Use global service

  String? myUserId;

  bool loading = true;
  bool _isSearching = false;
  bool _isLoadingMore = false;

  int _currentPage = 1;
  int _totalPage = 1;

  final ScrollController _scrollController = ScrollController();

  List<Conversation> conversations = [];
  List<Conversation> filteredConversations = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // ✅ Delay heavy work until AFTER first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        loadConversations(loadMore: true);
      }
    });
  }

  Future<void> _init() async {
    await _loadUserId();
    await loadConversations();
    await _subscribeToPusher();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    myUserId = prefs.getString("member_id");
    print("My User ID: $myUserId");
  }

  // ================= PUSHER SUBSCRIPTION =================

  Future<void> _subscribeToPusher() async {
    // ✅ Use global pusher service to subscribe
    await _pusherService.subscribe(
      channelName: 'message_sendby_global',
      onEvent: (data) {
        print("📩 Pusher Event via Service: $data");

        if (data.containsKey('unread_message')) {
          _handleUnreadCounterEvent(data);
        }
      },
    );
  }

  // ================= API =================

  Future<void> loadConversations({bool loadMore = false}) async {
    if (myUserId == null) return;
    if (_isLoadingMore) return;
    if (loadMore && _currentPage > _totalPage) return;

    if (loadMore) {
      _isLoadingMore = true;
    } else {
      if (!loadMore) {
        loading = conversations.isEmpty; // only show loader first time
      }
      _currentPage = 1;
    }

    final pageData = await ConversationService.fetchConversations(
      myUserId!,
      page: _currentPage,
    );
    print("===== BACKEND CONVERSATIONS =====");
    for (var c in pageData.conversations) {
      print("Room: ${c.chatroomId}  Unread: ${c.unreadCount}");
    }
    if (!mounted) return;
    setState(() {
      _totalPage = pageData.totalPage;

      if (!loadMore) {
        // First page → replace everything (backend is source of truth)
        conversations = pageData.conversations;
      } else {
        // Pagination → only append new ones
        for (final convo in pageData.conversations) {
          final index = conversations.indexWhere(
                (c) => c.chatroomId == convo.chatroomId,
          );

          if (index == -1) {
            conversations.add(convo);
          }
        }
      }

      if (!_isSearching) {
        filteredConversations = List.from(conversations);
      }

      _currentPage++;
      loading = false;
      _isLoadingMore = false;
    });
  }

  // ================= HANDLERS =================

  /// 🔴 UNREAD COUNTER EVENT
  void _handleUnreadCounterEvent(Map<String, dynamic> data) async {
    final String eventUserId = data['user_id'].toString();
    final String channelId =
    (data['channel_id'] ?? data['room_id'] ?? '').toString();

    if (eventUserId != myUserId) return;
    if (channelId.isEmpty) return;

    final isChatOpen =
        ActiveChatTracker.activeChatroomId == channelId;

    if (isChatOpen) {
      // If chat is open, ignore unread event completely
      return;
    }

    // 🔥 Always refresh from backend (single source of truth)
    await loadConversations();
  }

  // void _onSearchChanged(String query) {
  //   final text = query.trim().toLowerCase();
  //
  //   if (text.isEmpty) {
  //     setState(() {
  //       _isSearching = false;
  //       filteredConversations = List.from(conversations);
  //     });
  //     return;
  //   }
  //
  //   setState(() {
  //     _isSearching = true;
  //
  //     filteredConversations = conversations.where((c) {
  //       final name = (c.otherUserName ?? '')
  //           .toString()
  //           .toLowerCase()
  //           .trim();
  //
  //       final project = (c.projectName ?? '')
  //           .toString()
  //           .toLowerCase()
  //           .trim();
  //
  //       final message = (c.lastMessage ?? '')
  //           .toString()
  //           .toLowerCase()
  //           .trim();
  //
  //       final date = DateFormatter
  //           .formatDateTime(c.lastMessageTime)
  //           .toString()
  //           .toLowerCase()
  //           .trim();
  //
  //       return name.contains(text) ||
  //           project.contains(text) ||
  //           message.contains(text) ||
  //           date.contains(text);
  //     }).toList();
  //
  //     // 🔥 WhatsApp-like ranking
  //     filteredConversations.sort((a, b) {
  //       final aScore = _getMatchScore(a, text);
  //       final bScore = _getMatchScore(b, text);
  //       return bScore.compareTo(aScore);
  //     });
  //   });
  // }
  //
  // int _getMatchScore(Conversation c, String text) {
  //   int score = 0;
  //
  //   final name = (c.otherUserName ?? '')
  //       .toString()
  //       .toLowerCase()
  //       .trim();
  //
  //   final project = (c.projectName ?? '')
  //       .toString()
  //       .toLowerCase()
  //       .trim();
  //
  //   final message = (c.lastMessage ?? '')
  //       .toString()
  //       .toLowerCase()
  //       .trim();
  //
  //   final date = DateFormatter
  //       .formatDateTime(c.lastMessageTime)
  //       .toString()
  //       .toLowerCase()
  //       .trim();
  //
  //   if (name.startsWith(text)) score += 100;
  //   if (name.contains(text)) score += 80;
  //
  //   if (project.contains(text)) score += 60;
  //
  //   if (message.contains(text)) score += 40;
  //
  //   if (date.contains(text)) score += 20;
  //
  //   return score;
  // }

  void _onSearchChanged(String query) {
    final text = query.trim().toLowerCase();

    if (text.isEmpty) {
      setState(() {
        _isSearching = false;
        filteredConversations = List.from(conversations);
      });
      return;
    }

    setState(() {
      _isSearching = true;

      filteredConversations = conversations.where((c) {
        final name = (c.otherUserName ?? '')
            .toString()
            .toLowerCase()
            .trim();

        final project = (c.projectName ?? '')
            .toString()
            .toLowerCase()
            .trim();

        final message = (c.lastMessage ?? '')
            .toString()
            .toLowerCase()
            .trim();

        return name.contains(text) ||
            project.contains(text) ||
            message.contains(text);
      }).toList();

      filteredConversations.sort((a, b) {
        final aScore = _getMatchScore(a, text);
        final bScore = _getMatchScore(b, text);
        return bScore.compareTo(aScore);
      });
    });
  }

  int _getMatchScore(Conversation c, String text) {
    int score = 0;

    final name = (c.otherUserName ?? '')
        .toString()
        .toLowerCase()
        .trim();

    final project = (c.projectName ?? '')
        .toString()
        .toLowerCase()
        .trim();

    final message = (c.lastMessage ?? '')
        .toString()
        .toLowerCase()
        .trim();

    if (name.startsWith(text)) score += 100;
    if (name.contains(text)) score += 80;

    if (project.contains(text)) score += 60;

    if (message.contains(text)) score += 40;

    return score;
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.primary),
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ColoredBox(
                color: Colors.white,
                child: _buildChatList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      print("🔄 App resumed → Reload conversations");
      loadConversations();
    }
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 45, 15, 25),
      color: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context); // 🔙 Back navigation
                    },
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    t('messages', fallback: "Messages"),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    smoothRoute(const NotificationScreen()),
                  );
                },
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_none,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    Positioned(
                      right: 2,
                      top: 0,
                      child: Container(
                        height: 8,
                        width: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF73CA1D),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          TextField(
            decoration: InputDecoration(
              hintText: t('search_message', fallback: "Search message...."),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 18,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.primary,
                size: 22,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: _onSearchChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildChatList() {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary,));
    }

    if (filteredConversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.chat_bubble_outline,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              t('no_messages_yet', fallback: "No messages yet"),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              t('start_conversation_hint', fallback: "Start a conversation and it will appear here"),
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black45,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.zero,
      itemCount: filteredConversations.length +
          (!_isSearching && _currentPage <= _totalPage ? 1 : 0),
      itemBuilder: (context, index) {
        if (!_isSearching &&
            index == filteredConversations.length) {
          return const Padding(
            padding: EdgeInsets.all(15),
            child: Center(child: CircularProgressIndicator(color: AppColors.primary,)),
          );
        }

        final c = filteredConversations[index];

        return ChatListItem(
          name: c.otherUserName,
          projectName: c.projectName,
          profileUrl: c.otherUserLogo,
          lastMessage: c.lastMessage,
          time: DateFormatter.formatDateTime(c.lastMessageTime),
          unreadCount: c.unreadCount,
          hasUnread: c.hasUnread,
          hasAttachment: c.hasAttachment,
          isImageAttachment: c.isImageAttachment,
          onTap: () async {

            await Navigator.push(
              context,
              CupertinoPageRoute(
                builder: (_) => ChatScreen(
                  name: c.otherUserName,
                  profileUrl: c.otherUserLogo,
                  chatroomId: c.chatroomId,
                  myUserId: myUserId!,
                  projectName: c.projectName,
                ),
              ),
            );

            // ✅ Refresh from backend after returning
            Future.delayed(const Duration(milliseconds: 150), () {
              loadConversations();
            });
          },
        );
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    // ✅ Unsubscribe using global service
    _pusherService.unsubscribe('message_sendby_global');

    _scrollController.dispose();
    super.dispose();
  }
}