import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/services/pusher_service.dart'; // ✅ Import global pusher service
import '../../../../core/widgets/chatboat/chat_bubble.dart';
import '../../../../core/widgets/chatboat/chat_input_field.dart';
import '../../../../Utils/auth_user.dart';
import '../../active_chat_tracker.dart';
import '../../data/models/chat_message_model.dart';
import '../../services/chat_attachment_service.dart';

class ChatScreen extends StatefulWidget {
  final String name;
  final String profileUrl;
  final String chatroomId;
  final String myUserId;
  final String projectName;

  const ChatScreen({
    super.key,
    required this.name,
    required this.profileUrl,
    required this.chatroomId,
    required this.myUserId,
    required this.projectName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  String? _receiverId;
  ChatMessage? _replyingTo;
  bool _isLoadingMessages = true;
  final _auth = AuthUser();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final PusherService _pusherService = PusherService(); // ✅ Use global service
  bool _subscribed = false;

  List<ChatMessage> messages = [];
  final List<String> _activeMemberIds = [];

  // Track online status of the other user
  bool _isOtherUserOnline = false;
  String? _otherUserId;

  // Search functionality
  bool _isSearching = false;
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  // Timer for debouncing refresh
  Timer? _refreshDebounceTimer;

  void _startReply(ChatMessage message) {
    setState(() {
      _replyingTo = message;
    });
  }

  void _cancelReply() {
    setState(() {
      _replyingTo = null;
    });
  }

  Future<void> readMessages() async {
    try {
      final response = await _auth.callApi(
        method: "GET",
        api: "/user/read_message",
        extraQuery: {"chatroom": widget.chatroomId},
        requireAuth: true,
      );
    } catch (e) {
      debugPrint("❌ Read message API error: $e");
    }
  }

  Future<void> justReadMessage({
    required String receiverId,
    required String messageId,
  }) async {
    try {
      await _auth.callApi(
        method: "GET",
        api: "/user/just_read",
        extraQuery: {
          "chatroom": widget.chatroomId,
          "receiver_id": receiverId,
          "message_id": messageId,
        },
        requireAuth: true,
      );
    } catch (e) {
      debugPrint("❌ just_read API error: $e");
    }
  }

  void _updateOnlineStatus() {
    if (_receiverId != null) {
      setState(() {
        _isOtherUserOnline = _activeMemberIds.contains(_receiverId);
      });
    }
  }

  String _decidePushTarget() {
    if (_receiverId == null) return "1";

    debugPrint("=================================");
    debugPrint("👤 My ID: ${widget.myUserId}");
    debugPrint("👤 Receiver ID: $_receiverId");
    debugPrint("👥 Active Members in Chat: $_activeMemberIds");
    debugPrint("🟢 Other User Online Status: $_isOtherUserOnline");
    debugPrint("=================================");

    String pushtarget = "1";

    final isReceiverInChat = _activeMemberIds.contains(_receiverId);

    if (isReceiverInChat || _isOtherUserOnline) {
      pushtarget = "";
      debugPrint("🚫 Push notification suppressed - user is active");
    } else {
      debugPrint("🔔 Push notification will be sent");
    }

    debugPrint("🚀 Final pushtarget: '$pushtarget'");
    return pushtarget;
  }

  // ---------------- FETCH MESSAGES ---------------- //
  Future<void> loadMessages({bool loadMore = false}) async {
    if (_isLoadingMore) return;
    if (!_hasMore && loadMore) return;

    if (loadMore) {
      _isLoadingMore = true;
    } else {
      _isLoadingMessages = true;
      _currentPage = 1;
    }

    final response = await _auth.callApi(
      method: "GET",
      api: "/user/message_list",
      extraQuery: {
        "chatroom": widget.chatroomId,
        "page": _currentPage.toString(),
      },
      requireAuth: true,
    );

    if (response != null && response['status'] == 1) {
      final List list = response["response"]?["data"]?["all_mesages"] ?? [];

      final loadedMessages = list
          .map((e) => ChatMessage.fromApi(e, widget.myUserId))
          .toList();

      // Extract other user's ID to enable online status and push targets
      if (_otherUserId == null || _receiverId == null) {
        for (final msg in loadedMessages) {
          if (!msg.isMe && msg.senderId.isNotEmpty) {
            _otherUserId = msg.senderId;
            _receiverId = msg.senderId;
            _updateOnlineStatus();
            break;
          }
        }
      }

      if (loadMore) {
        setState(() {
          messages.addAll(loadedMessages);
          _hasMore = list.isNotEmpty;
          _currentPage++;
        });
      } else {
        setState(() {
          messages = loadedMessages;
          _hasMore = list.isNotEmpty;
          _currentPage = 2;
        });
      }
    }

    _isLoadingMessages = false;
    _isLoadingMore = false;
  }

  // ---------------- PUSHER SUBSCRIPTION ---------------- //
  Future<void> subscribeToPusher() async {
    if (_subscribed) {
      debugPrint("⚠️ Already subscribed to ${widget.chatroomId}");
      return;
    }

    debugPrint("📡 Initializing Pusher...");
    await _pusherService.init(); // 🔥 THIS WAS MISSING

    debugPrint("📡 Subscribing to ${widget.chatroomId} via PusherService");

    await _pusherService.subscribe(
      channelName: widget.chatroomId,
      onEvent: _onPusherEvent,
    );

    _subscribed = true;
    debugPrint("✅ Subscribed successfully via PusherService");
  }

  void _onPusherEvent(Map<String, dynamic> data) {
    debugPrint("📡 RAW PUSHER EVENT: ${jsonEncode(data)}");

    Map<String, dynamic> eventData = data;

    // If event wrapped inside "data"
    if (data.containsKey("data") && data["data"] is Map) {
      eventData = Map<String, dynamic>.from(data["data"]);
    }

    if (eventData.containsKey("message_id")) {
      _addMessageToUI(eventData);
    } else {
      debugPrint("⚠️ message_id not found in event");
    }
  }

  // 🔥 DIRECT MESSAGE ADDING - NO API CALL NEEDED
  void _addMessageToUI(Map<String, dynamic> data) {
    if (data["roomid"]?.toString() != widget.chatroomId) {
      debugPrint("⏭️ Event for different room, skipping");
      return;
    }

    final senderId = data["senderid"]?.toString() ?? "";

    // Skip messages from self
    if (senderId == widget.myUserId) {
      debugPrint("⏭️ Self message, ignoring");
      return;
    }

    // Check for duplicate
    final messageId = data["message_id"]?.toString() ?? "";
    if (messages.any((m) => m.id == messageId)) {
      debugPrint("⏭️ Duplicate message, skipping");
      return;
    }

    debugPrint("✅ ADDING MESSAGE FROM PUSHER DIRECTLY");

    // Parse timestamp
    DateTime timestamp = DateTime.now();
    try {
      String dateStr = data["created_datetime"]?.toString() ?? "";
      if (dateStr.contains(" ")) {
        dateStr = dateStr.replaceFirst(" ", "T");
      }
      timestamp = DateTime.parse(dateStr);
    } catch (e) {}

    // Determine message type
    final messageType = data["type"]?.toString().toUpperCase() ?? "TEXT";
    final isImage = messageType == "IMAGE";
    final isFile = messageType == "ATTACHMENT" || messageType == "FILE";

    // Get attachment URL
    String? attachmentUrl;
    if (data.containsKey("attachment") && data["attachment"] != null) {
      attachmentUrl = data["attachment"].toString();
    }

    // Update online status if available
    // Initialize other user ID if not already set
    if (_otherUserId == null || _receiverId == null) {
      _otherUserId = senderId;
      _receiverId = senderId;
      _updateOnlineStatus();
    }

    // Update online status if available
    if (data["sender_profile"] != null && data["sender_profile"] is Map) {
      final onlineStatus = data["sender_profile"]["online_status"] == true;
      if (senderId == _otherUserId) {
        setState(() {
          _isOtherUserOnline = onlineStatus;
        });
      }
    }

    // Create message
    final newMessage = ChatMessage(
      id: messageId,
      senderId: senderId,
      message: data["message"] ?? "",
      timestamp: timestamp,
      isMe: false,
      attachmentUrl: attachmentUrl,
      isImage: isImage,
      isFile: isFile,
      parentMessage: null,
    );

    debugPrint("✅ Message content: ${newMessage.message}");

    // Add to UI
    setState(() {
      messages.insert(0, newMessage);
    });

    // Scroll to bottom
    _scrollToBottom();

    // Mark as read
    if (mounted) {
      debugPrint("📖 Marking entire chat as read");

      // Mark individual message
      justReadMessage(receiverId: senderId, messageId: newMessage.id);

      // 🔥 IMPORTANT: Reset backend unread counter
      readMessages();
    }
  }

  // 🔥 Debounced refresh for unread events
  void _debouncedRefresh() {
    _refreshDebounceTimer?.cancel();
    _refreshDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      _refreshMessages();
    });
  }

  // 🔥 Backup: Refresh messages from API (only used when unread events come)
  Future<void> _refreshMessages() async {
    debugPrint("🔄 Refreshing messages from API...");

    try {
      final response = await _auth.callApi(
        method: "GET",
        api: "/user/message_list",
        extraQuery: {"chatroom": widget.chatroomId, "page": "1"},
        requireAuth: true,
      );

      if (response != null && response['status'] == 1) {
        final List list = response["response"]?["data"]?["all_mesages"] ?? [];

        if (list.isNotEmpty) {
          final latestMessage = list.last;
          final messageId = latestMessage["message_id"].toString();
          final senderId = latestMessage["senderid"]?.toString() ?? "";

          // Skip if from self
          if (senderId == widget.myUserId) return;

          // Skip if already exists
          if (messages.any((m) => m.id == messageId)) return;

          final newMessage = ChatMessage.fromApi(
            latestMessage,
            widget.myUserId,
          );

          debugPrint(
            "✅ Adding message from API refresh: ${newMessage.message}",
          );

          setState(() {
            messages.insert(0, newMessage);
          });

          _scrollToBottom();
        }
      }
    } catch (e) {
      debugPrint("❌ Error refreshing messages: $e");
    }
  }

  // ---------------- SEND MESSAGE ---------------- //
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final tempId = DateTime.now().millisecondsSinceEpoch.toString();

    setState(() {
      messages.insert(
        0,
        ChatMessage(
          id: tempId,
          senderId: widget.myUserId,
          message: text,
          timestamp: DateTime.now(),
          isMe: true,
          isSending: true,
          parentMessage: _replyingTo,
        ),
      );
    });

    _scrollToBottom();
    _controller.clear();

    final pushtarget = _decidePushTarget();

    final requestBody = {
      "parent_id": _replyingTo?.id ?? "0",
      "channel_id": widget.chatroomId,
      "message": text,
      "attachment": "",
      "pushtarget": pushtarget,
    };

    debugPrint("📤 SEND MESSAGE REQUEST: ${jsonEncode(requestBody)}");

    final response = await _auth.callApi(
      method: "CUSTOM_POST",
      api: "/user/sendmessage",
      data: requestBody,
      requireAuth: true,
    );

    if (response != null && response['status'] == 1) {
      final data = response['response']?['data'];

      setState(() {
        final index = messages.indexWhere((m) => m.id == tempId);
        if (index != -1) {
          messages[index] = ChatMessage(
            id: data?['message_id']?.toString() ?? tempId,
            senderId: widget.myUserId,
            message: text,
            timestamp:
                DateTime.tryParse(data?['created_datetime'] ?? '') ??
                DateTime.now(),
            isMe: true,
            parentMessage: _replyingTo,
            isSending: false,
          );
        }
        _cancelReply();
      });
    } else {
      setState(() {
        messages.removeWhere((m) => m.id == tempId);
      });
      _showErrorSnackbar(
        t('failed_to_send_message', fallback: 'Failed to send message'),
      );
    }
  }

  // ---------------- ATTACHMENT ---------------- //
  Future<void> pickAndUploadAttachment() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx', 'txt'],
    );

    if (result == null) return;

    final file = File(result.files.single.path!);
    final fileName = result.files.single.name;
    final fileSize = result.files.single.size;

    if (fileSize > 10 * 1024 * 1024) {
      _showErrorSnackbar(
        t('file_too_large', fallback: 'File is too large (max 10MB)'),
      );
      return;
    }

    final tempId = DateTime.now().millisecondsSinceEpoch.toString();

    setState(() {
      messages.insert(
        0,
        ChatMessage(
          id: tempId,
          senderId: widget.myUserId,
          message: t('uploading_file', fallback: "Uploading $fileName..."),
          timestamp: DateTime.now(),
          isMe: true,
          isUploading: true,
        ),
      );
    });

    _scrollToBottom();

    final service = ChatAttachmentService();
    final attachment = await service.uploadAttachment(file);

    if (attachment == null) {
      setState(() {
        final index = messages.indexWhere((m) => m.id == tempId);
        if (index != -1) {
          messages[index] = ChatMessage(
            id: tempId,
            senderId: widget.myUserId,
            message: t(
              'failed_to_upload',
              fallback: "Failed to upload $fileName",
            ),
            timestamp: DateTime.now(),
            isMe: true,
            isUploading: false,
          );
        }
      });
      _showErrorSnackbar(
        t('failed_to_upload_file', fallback: 'Failed to upload file'),
      );
      return;
    }

    await sendAttachmentMessage(attachment, tempId);
  }

  Future<void> sendAttachmentMessage(
    Map<String, dynamic> attachment,
    String tempId,
  ) async {
    final pushtarget = _decidePushTarget();

    final response = await _auth.callApi(
      method: "CUSTOM_POST",
      api: "/user/sendmessage",
      data: {
        "parent_id": "0",
        "channel_id": widget.chatroomId,
        "message": "",
        "attachment": jsonEncode(attachment),
        "pushtarget": pushtarget,
      },
      requireAuth: true,
    );

    if (response != null && response['status'] == 1) {
      setState(() {
        final index = messages.indexWhere((m) => m.id == tempId);
        if (index != -1) {
          messages[index] = ChatMessage(
            id:
                response['response']?['data']?['message_id']?.toString() ??
                tempId,
            senderId: widget.myUserId,
            message: "",
            timestamp: DateTime.now(),
            isMe: true,
            attachmentUrl: attachment["file_url"],
            isImage: attachment["is_image"] == true,
            isFile: attachment["is_image"] != true,
            isUploading: false,
          );
        }
      });
    } else {
      setState(() {
        final index = messages.indexWhere((m) => m.id == tempId);
        if (index != -1) {
          messages[index] = ChatMessage(
            id: tempId,
            senderId: widget.myUserId,
            message: t(
              'failed_to_send_attachment',
              fallback: "Failed to send attachment",
            ),
            timestamp: DateTime.now(),
            isMe: true,
            isUploading: false,
          );
        }
      });
      _showErrorSnackbar(
        t('failed_to_send_attachment', fallback: 'Failed to send attachment'),
      );
    }
  }

  // ---------------- SCROLL ---------------- //
  void _scrollToBottom({bool force = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      if (force || _scrollController.offset <= 150) {
        _scrollController.jumpTo(0.0);
      }
    });
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> deleteMessage(ChatMessage message) async {
    try {
      final response = await _auth.callApi(
        method: "POST",
        api: "/user/delete_msg",
        data: {"chatroom": widget.chatroomId, "message_id": message.id},
        requireAuth: true,
      );

      if (response != null &&
          response['status'] == 1 &&
          response['response']?['status'] == 1) {
        setState(() {
          final index = messages.indexWhere((m) => m.id == message.id);
          if (index != -1) {
            final deletedText =
                response['response']?['msg_txt'] ??
                response['response']?['message'] ??
                '';

            messages[index] = messages[index].copyWith(
              message: deletedText,
              isDeleted: true,
              attachmentUrl: null,
              isImage: false,
              isFile: false,
            );
          }
        });
      } else {
        _showErrorSnackbar(
          t('failed_to_delete_message', fallback: 'Failed to delete message'),
        );
      }
    } catch (e) {
      _showErrorSnackbar(t('delete_error', fallback: 'Delete error: $e'));
    }
  }

  @override
  void initState() {
    super.initState();
    ActiveChatTracker.activeChatroomId = widget.chatroomId;

    _initChat(); // call directly

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 1000 &&
          !_isLoadingMore &&
          _hasMore) {
        loadMessages(loadMore: true);
      }
    });
  }

  Future<void> _initChat() async {
    await Future.wait([readMessages(), loadMessages()]);

    await subscribeToPusher();
  }

  @override
  void dispose() {
    _refreshDebounceTimer?.cancel();

    // 🔥 Ensure everything marked read before leaving
    readMessages();

    ActiveChatTracker.activeChatroomId = null;

    if (_subscribed) {
      _pusherService.unsubscribe(widget.chatroomId);
    }

    _activeMemberIds.clear();
    _scrollController.dispose();
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<ChatMessage> get filteredMessages {
    if (_searchQuery.trim().isEmpty) return messages;
    return messages.where((msg) {
      return msg.message.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (msg.fileName != null &&
              msg.fileName!.toLowerCase().contains(_searchQuery.toLowerCase()));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (MediaQuery.of(context).viewInsets.bottom > 0) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: _isSearching
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _isSearching = false;
                    _searchQuery = '';
                    _searchController.clear();
                  });
                },
              )
            : null,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                cursorColor: Colors.white,
                cursorHeight: 20,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  hintText: t('search_message', fallback: "Search message..."),
                  hintStyle: const TextStyle(color: Colors.white60),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              )
            : Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        backgroundImage: widget.profileUrl.isNotEmpty
                            ? NetworkImage(widget.profileUrl)
                            : null,
                        radius: 16,
                        backgroundColor: Colors.white,
                        child: widget.profileUrl.isEmpty
                            ? Text(
                                widget.name.isNotEmpty
                                    ? widget.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                      if (_otherUserId != null)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _isOtherUserOnline
                                  ? Colors.green
                                  : Colors.grey,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        if (_otherUserId != null)
                          Text(
                            _isOtherUserOnline
                                ? t('online', fallback: 'Online')
                                : t('offline', fallback: 'Offline'),
                            style: TextStyle(
                              fontSize: 11,
                              color: _isOtherUserOnline
                                  ? Colors.greenAccent
                                  : Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        if (widget.projectName.isNotEmpty &&
                            _otherUserId == null)
                          Text(
                            widget.projectName,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
        actions: [
          if (_isSearching)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                if (_searchController.text.isEmpty) {
                  setState(() {
                    _isSearching = false;
                    _searchQuery = '';
                  });
                } else {
                  setState(() {
                    _searchQuery = '';
                    _searchController.clear();
                  });
                }
              },
            )
          else
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                setState(() {
                  _isSearching = true;
                });
              },
            ),
        ],
      ),
      body: SafeArea(
        child: messages.isEmpty && _isLoadingMessages
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : filteredMessages.isEmpty && _searchQuery.isNotEmpty
            ? Center(
                child: Text(
                  t('no_messages_found', fallback: "No messages found"),
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                ),
              )
            : RepaintBoundary(
                child: ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: true,
                  cacheExtent: 1000,
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  itemCount: filteredMessages.length,
                  itemBuilder: (_, index) {
                    final message = filteredMessages[index];
                    return ChatBubble(
                      message: message,
                      key: ValueKey(message.id),
                      onDownload: _openFile,
                      onDelete: deleteMessage,
                      onReply: _startReply,
                    );
                  },
                ),
              ),
      ),
      bottomNavigationBar: AnimatedPadding(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_replyingTo != null)
              Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                  border: Border(
                    left: BorderSide(color: AppColors.primary, width: 4),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _replyingTo!.isMe
                                ? t('you', fallback: "You")
                                : widget.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _replyingTo!.message.isNotEmpty
                                ? _replyingTo!.message
                                : t('attachment', fallback: "Attachment"),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: _cancelReply,
                    ),
                  ],
                ),
              ),
            ChatInputField(
              controller: _controller,
              onSend: sendMessage,
              onAttach: pickAndUploadAttachment,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openFile(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showErrorSnackbar(
          t('cannot_open_file', fallback: 'Cannot open this file'),
        );
      }
    } catch (e) {
      _showErrorSnackbar(
        t('error_opening_file', fallback: 'Error opening file: $e'),
      );
    }
  }
}
