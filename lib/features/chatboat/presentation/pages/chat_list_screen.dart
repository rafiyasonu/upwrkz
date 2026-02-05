import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/constants/colors.dart';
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
    with WidgetsBindingObserver {

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();
  bool _pusherInitialized = false;
  bool _isConnected = false;
  bool _unreadInitialized = false;

  final Set<String> _subscribedChannels = {};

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

    _init();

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
    await _initPusher();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    myUserId = prefs.getString("member_id");
    print(myUserId);
  }

  // ================= API =================

  Future<void> loadConversations({bool loadMore = false}) async {
    if (myUserId == null) return;
    if (_isLoadingMore) return;
    if (loadMore && _currentPage > _totalPage) return;

    if (loadMore) {
      _isLoadingMore = true;
    } else {
      loading = true;
      _currentPage = 1;
    }

    final pageData = await ConversationService.fetchConversations(
      myUserId!,
      page: _currentPage,
    );

    setState(() {
      _totalPage = pageData.totalPage;

      if (!_unreadInitialized) {
        // ✅ FIRST LOAD ONLY → trust backend unread
        conversations = pageData.conversations;
        _unreadInitialized = true;
      } else {
        // ❌ Ignore backend unread afterwards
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

  // ================= PUSHER =================

  Future<void> _initPusher() async {
    if (_pusherInitialized) return;

    await _pusher.init(
      apiKey: "12e85646f71c57acb78a",
      cluster: "ap2",
      onConnectionStateChange: (current, previous) {
        print("🟢 Pusher: $previous → $current");
        _isConnected = current == 'CONNECTED';
      },
      onError: (message, code, exception) {
        print("❌ Pusher error: $message");
      },
    );

    await _pusher.connect();
    _pusherInitialized = true;

    _subscribeToGlobalChannel();
  }

  void _subscribeToGlobalChannel() {
    const channelName = 'message_sendby_global';

    if (_subscribedChannels.contains(channelName)) return;
    _subscribedChannels.add(channelName);

    _pusher.subscribe(
      channelName: channelName,
      onEvent: (event) {
        if (event.data == null) return;

        final data = jsonDecode(event.data!);
        print("📩 Pusher Event: $data");

        if (data.containsKey('unread_message')) {
          _handleUnreadCounterEvent(data);
        }

      },
    );
  }

  // ================= HANDLERS =================

  /// 🔴 UNREAD COUNTER EVENT
  void _handleUnreadCounterEvent(Map<String, dynamic> data) {
    final String eventUserId = data['user_id'].toString();
    final String channelId =
    (data['channel_id'] ?? data['room_id'] ?? '').toString();

    // ❌ Not for current user
    if (eventUserId != myUserId) return;

    // ❌ Invalid channel
    if (channelId.isEmpty) return;

    // ❌ Chat already open
    if (ActiveChatTracker.activeChatroomId == channelId) {
      debugPrint("🟢 Chat open → ignoring unread");
      return;
    }

    final index =
    conversations.indexWhere((c) => c.chatroomId == channelId);

    if (index == -1) return;

    setState(() {
      final convo = conversations[index];

      // ✅ ONLY increment by 1 (pusher = incremental)
      convo.unreadCount += 1;
      convo.hasUnread = true;

      // move chat to top
      conversations.removeAt(index);
      conversations.insert(0, convo);

      if (!_isSearching) {
        filteredConversations = List.from(conversations);
      }
    });
  }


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
      filteredConversations = conversations
          .where((c) =>
          c.otherUserName.toLowerCase().contains(text))
          .toList();
    });
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(),
          SizedBox(height: 5),
          Expanded(child: _buildChatList()),
          SizedBox(height: 5),
        ],
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        ActiveChatTracker.activeChatroomId != null) {
      final index = conversations.indexWhere(
            (c) => c.chatroomId == ActiveChatTracker.activeChatroomId,
      );

      if (index != -1) {
        setState(() {
          conversations[index].unreadCount = 0;
          conversations[index].hasUnread = false;

          if (!_isSearching) {
            filteredConversations = List.from(conversations);
          }
        });
      }
    }
  }

  Future<void> _ensurePusherConnected() async {
    if (!_pusherInitialized) {
      await _initPusher();
      return;
    }

    if (_isConnected) {
      print("✅ Pusher already connected");
      return;
    }

    print("🔄 Reconnecting pusher...");
    await _pusher.connect();
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 45, 15, 22),
      color: const Color(0xFF71BF54),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Messages",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const NotificationScreen()),
                  );
                },
                child: const Icon(Icons.notifications,
                    size: 20, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            decoration: InputDecoration(
              hintText: "Search message....",
              filled: true,
              fillColor: Colors.white,
              isDense: true, // 👈 makes it compact
              contentPadding: const EdgeInsets.symmetric(
                vertical: 14, // 👈 decrease this (8–10 works well)
                horizontal: 18,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.primary,
                size: 22, // 👈 slightly smaller icon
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
    // 🌱 EMPTY STATE
    if (filteredConversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.chat_bubble_outline,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              "No messages yet",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            SizedBox(height: 6),
            Text(
              "Start a conversation and it will appear here",
              style: TextStyle(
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
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  name: c.otherUserName,
                  profileUrl: c.otherUserLogo,
                  chatroomId: c.chatroomId,
                  myUserId: myUserId!,
                  projectName: c.projectName,
                ),
              ),
            );


            final index = conversations.indexWhere(
                  (item) => item.chatroomId == c.chatroomId,
            );

            if (index != -1) {
              setState(() {
                conversations[index].unreadCount = 0;
                conversations[index].hasUnread = false;

                if (!_isSearching) {
                  filteredConversations = List.from(conversations);
                }
              });
            }


          },
        );
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _pusher.unsubscribe(channelName: 'message_sendby_global');
    _scrollController.dispose();
    super.dispose();
  }

}
