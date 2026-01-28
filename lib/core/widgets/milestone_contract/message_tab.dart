import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/chatboat/data/models/chat_message_model.dart';
import '../../../features/contract/data/models/chat_model.dart';
import '../../session/session.dart';
import '../chatboat/chat_bubble.dart';
import '../chatboat/chat_input_field.dart';

class MessagesTab extends StatefulWidget {
  final String contractId;
  const MessagesTab({super.key, required this.contractId});

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}
class _MessagesTabState extends State<MessagesTab> {
  bool _loading = true;
  final AuthUser _auth = AuthUser();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final PusherChannelsFlutter _pusher =
  PusherChannelsFlutter.getInstance();

  PusherChannel? _channel;
  bool _pusherInitialized = false;

  ChatApiResponse? chatResponse;
  List<ChatMessage> messages = [];

  String get chatroomId =>
      chatResponse!.data.activeChat.conversationsId;

  String? get myUserId => userSession.memberId;

  Future<void> _openFile(String url) async {
    final uri = Uri.parse(url);

    try {
      // First try normal launch
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
      );

      if (!launched) {
        // Fallback to external browser
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      debugPrint("❌ URL open failed: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to open file"),
        ),
      );
    }
  }


  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _loadChatMeta();
    await _loadMessages();
    await _initPusher();

    setState(() {
      _loading = false;
    });
  }

  @override
  void dispose() {
    if (_channel != null && chatResponse != null) {
      _pusher.unsubscribe(channelName: chatroomId);
    }
    _pusher.disconnect();

    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }



  Future<void> _loadChatMeta() async {
    final res = await _auth.callApi(
      method: "GET",
      api: "/workroom/message",
      data: {
        "contract_id": widget.contractId,
      },
    );

    chatResponse = ChatApiResponse.fromJson(res);
  }
  Future<void> _loadMessages() async {
    if (chatResponse == null) return;

    final res = await _auth.callApi(
      method: "GET",
      api: "/user/message_list",
      data: {
        "chatroom": chatroomId,
        "page": "1", // ✅ string
      },
    );

    if (res == null || res["status"] != 1) return;

    final List list =
        res["response"]?["data"]?["all_mesages"] ?? [];

    messages = list
        .map((e) => ChatMessage.fromApi(e, myUserId ?? ""))
        .toList()
        .reversed
        .toList();

    setState(() {});
    _scrollToBottom();
  }

  Future<void> _initPusher() async {
    if (_pusherInitialized) return;

    await _pusher.init(
      apiKey: "12e85646f71c57acb78a",
      cluster: "ap2",
    );

    await _pusher.connect();
    _pusherInitialized = true;

    _channel = await _pusher.subscribe(
      channelName: chatroomId,
      onEvent: (event) {
        if (event.data == null) return;

        final data = jsonDecode(event.data!);

        if (data["roomid"].toString() != chatroomId) return;

        final messageId = data["message_id"].toString();
        if (messages.any((m) => m.id == messageId)) return;

        final msg = ChatMessage(
          id: messageId,
          senderId: data["senderid"].toString(),
          message: data["message"] ?? "",
          timestamp: DateTime.parse(
            data["created_datetime"].replaceFirst(" ", "T"),
          ),
          isMe: myUserId != null &&
              data["senderid"].toString() == myUserId,

          attachmentUrl: data["attachment"],
          isImage: data["type"] == "IMAGE",
          isFile: data["type"] == "ATTACHMENT",
        );

        setState(() => messages.add(msg));
        _scrollToBottom();
      },
    );
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    _controller.clear();

    await _auth.callApi(
      method: "POST",
      api: "/user/sendmessage",
      data: {
        "parent_id": "0", // ✅ string
        "channel_id": chatroomId,
        "message": text,
        "attachment": "",
      },
    );

  }


  @override
  Widget build(BuildContext context) {
    if (_loading || chatResponse == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PROFILE IMAGE
              const Padding(
                padding: EdgeInsets.fromLTRB(15, 15, 0, 0),
                child: CircleAvatar(
                  radius: 22.5,
                  backgroundImage: AssetImage("assets/images/profileimg.png"),
                ),
              ),

              const SizedBox(width: 12),

              /// MAIN CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// NAME + FLAG + STATUS BADGE
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 15, 10, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Text(
                                "Rafiya Parween",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Image.asset(
                                "assets/images/flag.png",
                                width: 20,
                                height: 20,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                      child: Text(
                        "Mobile App Developer",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 2),

        SizedBox(
          height: 500,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xffF4F6FA), // light chat background
              borderRadius: BorderRadius.circular(16),
            ),
            child: _messagesView(),
          ),
        ),
      ],
    );
  }

  Widget _messagesView() {
    final activeChat = chatResponse!.data.activeChat;
    return Column(
      children: [
        /// 🔹 MESSAGE BOARD HEADER
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(
              bottom: BorderSide(color: Color(0xffE5E7EB)),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: activeChat.avatar.isNotEmpty
                    ? NetworkImage(activeChat.avatar)
                    : const AssetImage("assets/images/profileimg.png")
                as ImageProvider,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activeChat.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    activeChat.onlineStatus ? "Online" : "Offline",
                    style: TextStyle(
                      fontSize: 12,
                      color: activeChat.onlineStatus
                          ? Colors.green
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        /// 🔹 MESSAGES
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 16,
            ),
            itemCount: messages.length,
            itemBuilder: (_, i) {
              return      ChatBubble(
                message: messages[i],
                onDownload: _openFile,
              );
            },
          ),
        ),

        /// 🔹 INPUT FIELD
        Container(
          padding: const EdgeInsets.only(top: 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: ChatInputField(
            controller: _controller,
            onSend: sendMessage,
            onAttach: pickAndUploadAttachment,
          ),
        ),
      ],
    );
  }
  Future<void> pickAndUploadAttachment() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null) return;

    final file = File(result.files.single.path!);

    // TODO: upload via your attachment API
    // then call sendMessage with attachment json
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

}
