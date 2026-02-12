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

  PusherChannel? _channel;
  List<ChatMessage> messages = [];
  final List<String> _activeMemberIds = [];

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

      if (response != null && response['status'] == 1) {
        debugPrint("✅ Messages marked as read");
      }
    } catch (e) {
      debugPrint("❌ Read message API error: $e");
    }
  }

  Future<void> justReadMessage({
    required String receiverId,
    required String messageId,
  }) async {
    try {
      final response = await _auth.callApi(
        method: "GET",
        api: "/user/just_read",
        extraQuery: {
          "chatroom": widget.chatroomId,
          "receiver_id": receiverId,
          "message_id": messageId,
        },
        requireAuth: true,
      );

      if (response != null && response['status'] == 1) {
        debugPrint("✅ Message $messageId marked as read");
      }
    } catch (e) {
      debugPrint("❌ just_read API error: $e");
    }
  }
  String _decidePushTarget() {
    if (_receiverId == null) return "1";

    debugPrint("👤 My ID: ${widget.myUserId}");
    debugPrint("👤 Receiver ID: $_receiverId");
    debugPrint("👥 Active Members: $_activeMemberIds");

    String pushtarget = "1";

    if (_activeMemberIds.contains(_receiverId)) {
      pushtarget = ""; // 🔥 Receiver is inside chat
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

        // 🔥 DETECT RECEIVER ID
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

  // ---------------- PUSHER ---------------- //
  Future<void> initPusherAndSubscribe() async {
    if (_pusherSubscribed) {
      debugPrint("⚠️ Pusher already subscribed, skipping");
      return;
    }

    _pusherSubscribed = true;

    try {
      _channel = await _pusher.subscribe(
        channelName: "presence-${widget.chatroomId}",

        onSubscriptionSucceeded: (data) {
          debugPrint("✅ Subscription succeeded");

          // Clear old list
          _activeMemberIds.clear();

          // Get members list
          final members = data?.members ?? [];

          for (var member in members) {
            _activeMemberIds.add(member.userId.toString());
          }

          debugPrint("👥 Active members: $_activeMemberIds");
        },

        onMemberAdded: (member) {
          final id = member.userId.toString();

          if (!_activeMemberIds.contains(id)) {
            _activeMemberIds.add(id);
          }

          debugPrint("➕ Member joined: $id");
          debugPrint("👥 Active members: $_activeMemberIds");
        },

        onMemberRemoved: (member) {
          final id = member.userId.toString();

          _activeMemberIds.remove(id);

          debugPrint("➖ Member left: $id");
          debugPrint("👥 Active members: $_activeMemberIds");
        },

        onEvent: (event) {
          if (event.data == null) return;

          final data = jsonDecode(event.data!);

          if (data["roomid"].toString() != widget.chatroomId) return;

          final senderId = data["senderid"].toString();

          if (senderId == widget.myUserId) return;

          final message = ChatMessage(
            id: data["message_id"].toString(),
            senderId: senderId,
            message: data["message"] ?? "",
            timestamp: DateTime.parse(
              data["created_datetime"].replaceFirst(" ", "T"),
            ),
            isMe: false,
            attachmentUrl: data["attachment"],
            isImage: data["type"] == "IMAGE",
            isFile: data["type"] == "ATTACHMENT",
          );

          setState(() => messages.add(message));
          _scrollToBottom();
        },
      );
    } catch (e) {
      debugPrint('❌ Pusher subscribe error: $e');
    }
  }

  // ---------------- SEND MESSAGE ---------------- //
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final tempId = DateTime.now().millisecondsSinceEpoch.toString();

    // 1️⃣ Optimistic message
    setState(() {
      messages.add(
        ChatMessage(
          id: tempId,
          senderId: widget.myUserId,
          message: text,
          timestamp: DateTime.now(),
          isMe: true,
          isSending: true,

          // 🔥 THIS IS THE KEY
          parentMessage: _replyingTo,
        ),
      );
    });

    _scrollToBottom();
    _controller.clear();


// 🔍 DEBUG PRESENCE STATE
    debugPrint("=================================");
    debugPrint("📡 Presence Members: $_activeMemberIds");
    debugPrint("📡 Members Count: ${_activeMemberIds.length}");
    debugPrint("📡 My ID: ${widget.myUserId}");
    debugPrint("📡 Chatroom: ${widget.chatroomId}");

    final pushtarget = _decidePushTarget();

    debugPrint("🚀 Final pushtarget value: '$pushtarget'");
    debugPrint("=================================");

    final requestBody = {
      "parent_id": _replyingTo?.id ?? "0",
      "channel_id": widget.chatroomId,
      "message": text,
      "attachment": "",
      "pushtarget": pushtarget,
    };

    debugPrint("📤 SEND MESSAGE REQUEST: ${jsonEncode(requestBody)}");

    // 2️⃣ API call
    final response = await _auth.callApi(
      method: "CUSTOM_POST",
      api: "/user/sendmessage",
      data: requestBody,
      requireAuth: true,
    );

    debugPrint("📥 SEND MESSAGE RESPONSE: ${jsonEncode(response)}");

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

            // 🔥 KEEP THE REPLY CONTEXT
            parentMessage: _replyingTo,
          );
        }
        _cancelReply();
      });
    }
    // 4️⃣ Failed → remove temp message
    else {
      setState(() {
        messages.removeWhere((m) => m.id == tempId);
      });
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

    // Show file size warning if too large (optional)
    if (fileSize > 10 * 1024 * 1024) { // 10MB limit
      _showErrorSnackbar('File is too large (max 10MB)');
      return;
    }

    final tempId = DateTime.now().millisecondsSinceEpoch.toString();

    // 1️⃣ Add optimistic message with uploading state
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

    // 2️⃣ Upload file
    final service = ChatAttachmentService();
    final attachment = await service.uploadAttachment(file);

    // 3️⃣ Handle upload failure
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
          );
        }
      });
      _showErrorSnackbar('Failed to upload file');
      return;
    }

    // 4️⃣ Send attachment message
    await sendAttachmentMessage(attachment, tempId);
  }

  Future<void> sendAttachmentMessage(
      Map<String, dynamic> attachment,
      String tempId,
      ) async {
    // 🔥 Decide pushtarget based on presence
    String pushtarget = "1";

// If both users are inside chat (2 members in presence channel)
    if (_activeMemberIds.length >= 2) {
      pushtarget = ""; // Don't send push
    }

    debugPrint("🚀 Sending pushtarget: $pushtarget");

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
          );
        }
      });
    } else {
      // Handle API error
      setState(() {
        final index = messages.indexWhere((m) => m.id == tempId);
        if (index != -1) {
          messages[index] = ChatMessage(
            id: tempId,
            senderId: widget.myUserId,
            message: "Failed to send attachment",
            timestamp: DateTime.now(),
            isMe: true,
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

      // Only auto-scroll if user is near the bottom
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

  // ---------------- HELPER METHODS ---------------- //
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
              message: deletedText, // ✅ backend text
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

    // MUST be first
    ActiveChatTracker.activeChatroomId = widget.chatroomId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initChat();
    });
  }

  Future<void> _initChat() async {
    // 1️⃣ Mark messages as read FIRST
    await readMessages();

    // 2️⃣ Load message list
    await loadMessages();

    // 3️⃣ Initialize Pusher
    await initPusherAndSubscribe();
  }


  @override
  void dispose() {
    ActiveChatTracker.activeChatroomId = null;

    try {
      _pusher.unsubscribe(
        channelName: "presence-${widget.chatroomId}",
      );
      _pusherSubscribed = false;
    } catch (e) {
      debugPrint('❌ Error unsubscribing Pusher: $e');
    }

    _activeMemberIds.clear(); // 🔥 also clear list

    _scrollController.dispose();
    _controller.dispose();

    super.dispose();
  }



  // ---------------- UI ---------------- //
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
        iconTheme: const IconThemeData(
          color: Colors.white, // 👈 back arrow color
        ),
        title: Row(
          children: [
            if (widget.profileUrl.isNotEmpty)
              CircleAvatar(
                backgroundImage: NetworkImage(widget.profileUrl),
                radius: 16,
              )
            else
              CircleAvatar(
                backgroundColor: Colors.white,
                radius: 16,
                child: Text(
                  widget.name.isNotEmpty ? widget.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: AppColors.primary),
                ),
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
                  if (widget.projectName.isNotEmpty)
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

      // ✅ CHAT LIST
      body: SafeArea(
        child: _isLoadingMessages
            ? const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        )
            : ListView.builder(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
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

      // ✅ INPUT FIELD (THIS IS THE KEY)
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
              // 🔁 REPLY PREVIEW BAR
              if (_replyingTo != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                    border: Border(
                      left: BorderSide(
                        color: AppColors.primary,
                        width: 4,
                      ),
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

              // 💬 INPUT FIELD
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
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        _showErrorSnackbar('Cannot open this file');
      }
    } catch (e) {
      _showErrorSnackbar('Error opening file: $e');
    }
  }
}