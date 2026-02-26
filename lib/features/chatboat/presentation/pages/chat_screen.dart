import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/chatboat/chat_bubble.dart';
import '../../../../core/widgets/chatboat/chat_input_field.dart';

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
  String? _receiverId;
  ChatMessage? _replyingTo;
  bool _pusherSubscribed = false;
  bool _isLoadingMessages = true;
  final _auth = AuthUser();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();

  PusherChannel? _roomChannel;
  PusherChannel? _presenceChannel;
  List<ChatMessage> messages = [];
  final List<String> _activeMemberIds = [];

  // Track online status of the other user
  bool _isOtherUserOnline = false;
  String? _otherUserId;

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
        extraQuery: {
          "chatroom": widget.chatroomId,
        },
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
  Future<void> loadMessages() async {
    debugPrint("📥 loadMessages() called");

    setState(() {
      _isLoadingMessages = true;
    });

    try {
      final response = await _auth.callApi(
        method: "GET",
        api: "/user/message_list",
        extraQuery: {
          "chatroom": widget.chatroomId,
          "page": "1",
        },
        requireAuth: true,
      );

      debugPrint("📦 message_list API response: $response");

      if (response != null && response['status'] == 1) {
        final List list =
            response["response"]?["data"]?["all_mesages"] ?? [];

        debugPrint("📊 Messages received from API: ${list.length}");

        final loadedMessages = list
            .map((e) => ChatMessage.fromApi(e, widget.myUserId))
            .toList()
            .reversed
            .toList();

        String? detectedReceiver;

        for (var msg in loadedMessages) {
          if (msg.senderId != widget.myUserId) {
            detectedReceiver = msg.senderId;
            break;
          }
        }

        setState(() {
          messages = loadedMessages;
          _receiverId = detectedReceiver;
          _otherUserId = detectedReceiver;
        });

        debugPrint("✅ Messages added to UI: ${messages.length}");
        debugPrint("🎯 Receiver ID detected: $_receiverId");
      } else {
        debugPrint("⚠️ message_list API returned invalid status");
      }
    } catch (e) {
      debugPrint("❌ loadMessages error: $e");
    }

    setState(() {
      _isLoadingMessages = false;
    });

    debugPrint("⬇️ Scrolling to bottom");
    _scrollToBottom(instant: true);
  }

  // ---------------- PUSHER SUBSCRIPTION ---------------- //
  Future<void> initPusherAndSubscribe() async {
    if (_pusherSubscribed) {
      debugPrint("⚠️ Already subscribed, skipping");
      return;
    }

    try {
      /// 🔹 1️⃣ Subscribe to message channel (EXACT channel name from logs)
      debugPrint("🔄 Subscribing to message channel: ${widget.chatroomId}");

      _roomChannel = await _pusher.subscribe(
        channelName: widget.chatroomId, // This should be "channel_room_1"
        onEvent: _onPusherEvent,
        onSubscriptionSucceeded: (_) {
          debugPrint("✅ Subscribed to message channel: ${widget.chatroomId}");
        },
        onSubscriptionError: (error) {
          debugPrint('❌ Message channel error: $error');
        },
      );

      /// 🔹 2️⃣ Subscribe to PRESENCE channel for online status
      final presenceChannelName = "presence-${widget.chatroomId}";
      debugPrint("🔄 Subscribing to presence channel: $presenceChannelName");

      _presenceChannel = await _pusher.subscribe(
        channelName: presenceChannelName,
        onEvent: (event) {
          debugPrint("📡 Presence event: ${event.eventName}");
        },
        onSubscriptionSucceeded: (data) {
          debugPrint("✅ Presence subscription succeeded");

          _activeMemberIds.clear();

          if (data?.members != null) {
            for (var member in data!.members) {
              final id = member.userId.toString();
              _activeMemberIds.add(id);
            }
          }

          debugPrint("👥 Active members: $_activeMemberIds");
          _updateOnlineStatus();
        },
        onMemberAdded: (member) {
          final id = member.userId.toString();
          debugPrint("➕ Member joined: $id");

          if (!_activeMemberIds.contains(id)) {
            _activeMemberIds.add(id);
          }

          _updateOnlineStatus();
        },
        onMemberRemoved: (member) {
          final id = member.userId.toString();
          debugPrint("➖ Member left: $id");

          _activeMemberIds.remove(id);
          _updateOnlineStatus();
        },
        onSubscriptionError: (error) {
          debugPrint("❌ Presence subscription error: $error");
        },
      );

      _pusherSubscribed = true;
      debugPrint("✅ All channels subscribed successfully");

    } catch (e) {
      debugPrint('❌ Channel subscribe error: $e');
    }
  }

  // 🔥 SIMPLIFIED EVENT HANDLER
  void _onPusherEvent(dynamic event) {
    debugPrint("🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴");
    debugPrint("📡 PUSHER EVENT RECEIVED!");
    debugPrint("📡 Event channel: ${event.channel}");
    debugPrint("📡 Event name: ${event.eventName}");
    debugPrint("🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴🔴");

    if (event.data == null) {
      debugPrint("⚠️ Event data is null");
      return;
    }

    try {
      final data = jsonDecode(event.data!);
      debugPrint("📦 RAW EVENT DATA: $data");

      // CASE 1: This is a MESSAGE event (has message_id)
      if (data.containsKey("message_id")) {
        debugPrint("✅✅✅ MESSAGE EVENT DETECTED!");
        _addMessageToUI(data);
      }
      // CASE 2: This is an UNREAD COUNT event
      else if (data.containsKey("unread_message")) {
        debugPrint("📊 UNREAD EVENT: ${data['unread_message']} for ${data['channel_id']}");

        // When we get unread event, refresh messages
        if (data["channel_id"] == widget.chatroomId) {
          _debouncedRefresh();
        }
      }
      else {
        debugPrint("⚠️ Unknown event type: ${data.keys}");
      }

    } catch (e, stackTrace) {
      debugPrint('❌ Error processing Pusher event: $e');
      debugPrint('📚 Stack trace: $stackTrace');
    }
  }

  // 🔥 DIRECT MESSAGE ADDING - NO API CALL NEEDED
  void _addMessageToUI(Map<String, dynamic> data) {
    // Verify it's for our room
    if (data["roomid"]?.toString() != widget.chatroomId) {
      debugPrint("⏭️ Event for different room: ${data['roomid']}");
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
      messages.add(newMessage);
    });

    // Scroll to bottom
    _scrollToBottom();

    // Mark as read
    if (mounted) {
      justReadMessage(
        receiverId: senderId,
        messageId: newMessage.id,
      );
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
        extraQuery: {
          "chatroom": widget.chatroomId,
          "page": "1",
        },
        requireAuth: true,
      );

      if (response != null && response['status'] == 1) {
        final List list =
            response["response"]?["data"]?["all_mesages"] ?? [];

        if (list.isNotEmpty) {
          final latestMessage = list.last;
          final messageId = latestMessage["message_id"].toString();
          final senderId = latestMessage["senderid"]?.toString() ?? "";

          // Skip if from self
          if (senderId == widget.myUserId) return;

          // Skip if already exists
          if (messages.any((m) => m.id == messageId)) return;

          final newMessage = ChatMessage.fromApi(latestMessage, widget.myUserId);

          debugPrint("✅ Adding message from API refresh: ${newMessage.message}");

          setState(() {
            messages.add(newMessage);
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
      messages.add(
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
            timestamp: DateTime.tryParse(
              data?['created_datetime'] ?? '',
            ) ?? DateTime.now(),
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
      _showErrorSnackbar('Failed to send message');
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
      _showErrorSnackbar('File is too large (max 10MB)');
      return;
    }

    final tempId = DateTime.now().millisecondsSinceEpoch.toString();

    setState(() {
      messages.add(
        ChatMessage(
          id: tempId,
          senderId: widget.myUserId,
          message: "Uploading $fileName...",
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
            message: "Failed to upload $fileName",
            timestamp: DateTime.now(),
            isMe: true,
            isUploading: false,
          );
        }
      });
      _showErrorSnackbar('Failed to upload file');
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
            id: response['response']?['data']?['message_id']?.toString() ??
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
            message: "Failed to send attachment",
            timestamp: DateTime.now(),
            isMe: true,
            isUploading: false,
          );
        }
      });
      _showErrorSnackbar('Failed to send attachment');
    }
  }

  // ---------------- SCROLL ---------------- //
  void _scrollToBottom({bool instant = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;

      if (maxScroll - currentScroll <= 100) {
        if (instant) {
          _scrollController.jumpTo(maxScroll);
        } else {
          _scrollController.animateTo(
            maxScroll,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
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
        data: {
          "chatroom": widget.chatroomId,
          "message_id": message.id,
        },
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
        _showErrorSnackbar('Failed to delete message');
      }
    } catch (e) {
      _showErrorSnackbar('Delete error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    ActiveChatTracker.activeChatroomId = widget.chatroomId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initChat();
    });
  }

  Future<void> _initChat() async {
    await readMessages();
    await loadMessages();
    await initPusherAndSubscribe();
  }

  @override
  void dispose() {
    _refreshDebounceTimer?.cancel();
    ActiveChatTracker.activeChatroomId = null;

    try {
      if (_roomChannel != null) {
        _pusher.unsubscribe(channelName: widget.chatroomId);
      }
      if (_presenceChannel != null) {
        _pusher.unsubscribe(channelName: "presence-${widget.chatroomId}");
      }
    } catch (e) {
      debugPrint('❌ Error unsubscribing Pusher: $e');
    }

    _activeMemberIds.clear();
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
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
        title: Row(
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
                    widget.name.isNotEmpty ? widget.name[0].toUpperCase() : '?',
                    style: const TextStyle(color: AppColors.primary),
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
                        color: _isOtherUserOnline ? Colors.green : Colors.grey,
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
                      _isOtherUserOnline ? 'Online' : 'Offline',
                      style: TextStyle(
                        fontSize: 11,
                        color: _isOtherUserOnline ? Colors.greenAccent : Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (widget.projectName.isNotEmpty && _otherUserId == null)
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
      ),
      body: SafeArea(
        child: _isLoadingMessages
            ? const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        )
            : ListView.builder(
          controller: _scrollController,
          reverse: false,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: messages.length,
          itemBuilder: (_, index) {
            final message = messages[index];
            return ChatBubble(
              message: message,
              onDownload: _openFile,
              onDelete: deleteMessage,
              onReply: _startReply,
            );
          },
        ),
      ),
      bottomNavigationBar: AnimatedPadding(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SafeArea(
          top: false,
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
                              _replyingTo!.isMe ? "You" : widget.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _replyingTo!.message.isNotEmpty
                                  ? _replyingTo!.message
                                  : "Attachment",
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
      ),
    );
  }

  Future<void> _openFile(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showErrorSnackbar('Cannot open this file');
      }
    } catch (e) {
      _showErrorSnackbar('Error opening file: $e');
    }
  }
}