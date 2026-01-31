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
  final _auth = AuthUser();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();

  PusherChannel? _channel;
  List<ChatMessage> messages = [];

  // ---------------- FETCH MESSAGES ---------------- //
  Future<void> loadMessages() async {
    final response = await _auth.callApi(
      method: "GET",
      api: "/user/message_list",
      extraQuery: {
        "chatroom": widget.chatroomId,
        "page": "1",
      },
      requireAuth: true,
    );

    if (response == null || response['status'] != 1) return;

    final List list = response["response"]?["data"]?["all_mesages"] ?? [];

    messages = list
        .map((e) => ChatMessage.fromApi(e, widget.myUserId))
        .toList()
        .reversed
        .toList();

    setState(() {});
    _scrollToBottom(instant: true);
  }

  // ---------------- PUSHER ---------------- //
  Future<void> initPusherAndSubscribe() async {
    try {
      _channel = await _pusher.subscribe(
        channelName: widget.chatroomId,
        onEvent: (event) {
          if (event.data == null) return;

          final data = jsonDecode(event.data!);
          print('pusher resp :${data}');
          // 🚫 Ignore wrong room
          if (data["roomid"].toString() != widget.chatroomId) return;

          final senderId = data["senderid"].toString();

          // ✅ IMPORTANT RULE:
          // If message is from current user → IGNORE (handled by optimistic update)
          if (senderId == widget.myUserId) return;
          print('sender id :${senderId}');
          print('user id :${widget.myUserId}');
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
      print('Pusher initialization error: $e');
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
        ),
      );
    });

    _scrollToBottom();
    _controller.clear();

    // 2️⃣ API call
    final response = await _auth.callApi(
      method: "CUSTOM_POST",
      api: "/user/sendmessage",
      data: {
        "parent_id": "0",
        "channel_id": widget.chatroomId,
        "message": text,
        "attachment": "",
      },
      requireAuth: true,
    );

    print('send  resp :${response}');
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
            ) ??
                DateTime.now(),
            isMe: true,
          );
        }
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
    final response = await _auth.callApi(
      method: "CUSTOM_POST",
      api: "/user/sendmessage",
      data: {
        "parent_id": "0",
        "channel_id": widget.chatroomId,
        "message": "",
        "attachment": jsonEncode(attachment),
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

  @override
  void initState() {
    super.initState();

    // Set active chatroom
    ActiveChatTracker.activeChatroomId = widget.chatroomId;

    // Load messages
    loadMessages();

    // Initialize Pusher
    initPusherAndSubscribe();
  }

  @override
  void dispose() {
    // Clear active chatroom
    ActiveChatTracker.activeChatroomId = null;

    // Unsubscribe from Pusher
    try {
      _pusher.unsubscribe(channelName: widget.chatroomId);
    } catch (e) {
      print('Error unsubscribing from Pusher: $e');
    }

    // Dispose controllers
    _scrollController.dispose();
    _controller.dispose();

    super.dispose();
  }

  // ---------------- UI ---------------- //
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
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
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(
              child: Text(
                'No messages yet.\nStart the conversation!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            )
                : ListView.builder(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
              itemCount: messages.length,
              itemBuilder: (_, index) {
                final message = messages[index];
                return ChatBubble(
                  message: message,
                  onDownload: _openFile,
                );
              },
            ),
          ),
          ChatInputField(
            controller: _controller,
            onSend: sendMessage,
            onAttach: pickAndUploadAttachment,
          ),
        ],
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