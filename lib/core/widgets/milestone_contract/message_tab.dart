import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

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

  Future<void> _downloadFile(String url, String fileName) async {
    try {
      // Android storage permission
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) return;
      }

      final dir = await getApplicationDocumentsDirectory();
      final savePath = "${dir.path}/$fileName";

      await Dio().download(
        url,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            debugPrint(
                "Downloading: ${(received / total * 100).toStringAsFixed(0)}%");
          }
        },
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Downloaded: $fileName")),
      );
    } catch (e) {
      debugPrint("Download error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Download failed")),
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

    final activeChat = chatResponse!.data.activeChat;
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

  // Widget _messageTabs() {
  //   return DefaultTabController(
  //     length: 2,
  //     child: Column(
  //       children: [
  //         Container(
  //           padding: const EdgeInsets.all(6),
  //           decoration: BoxDecoration(
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(10),
  //             boxShadow: [
  //               BoxShadow(
  //                 color: Colors.black.withOpacity(0.05),
  //                 blurRadius: 6,
  //                 offset: const Offset(0, 2),
  //               ),
  //             ],
  //           ),
  //           child: TabBar(
  //             dividerColor: Colors.transparent,
  //             labelPadding: EdgeInsets.zero,
  //             indicator: BoxDecoration(
  //               color: AppColors.primary,
  //               borderRadius: BorderRadius.circular(10),
  //             ),
  //             labelColor: Colors.white,
  //             unselectedLabelColor: Colors.black87,
  //             tabs: const [
  //               Tab(
  //                 child: SizedBox(
  //                   height: 40,
  //                   child: Center(child: Text("Messages")),
  //                 ),
  //               ),
  //               Tab(
  //                 child: SizedBox(
  //                   height: 40,
  //                   child: Center(child: Text("Attachments")),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //
  //         const SizedBox(height: 10),
  //
  //         /// ✅ Bounded by parent SizedBox
  //         Expanded(
  //           child: TabBarView(
  //             children: [
  //               _messagesView(),
  //               _attachmentstabContent(),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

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
              return ChatBubble(
                message: messages[i],
                onDownload: _downloadFile,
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
            onAttach: () {},
          ),
        ),
      ],
    );
  }

  Widget _attachmentstabContent() {
    final attachments = messages
        .where((m) => m.attachmentUrl != null)
        .toList();

    if (attachments.isEmpty) {
      return const Center(child: Text("No attachments"));
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: attachments.map((m) {
          return _fileItem(
            fileName: m.attachmentUrl!.split('/').last,
            icon: Icons.insert_drive_file,
            fileUrl: m.attachmentUrl!,
          );
        }).toList(),
      ),
    );

  }

  Widget _fileItem({
    required String fileName,
    required IconData icon,
    required String fileUrl,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 95,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xfff5f5f5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: Colors.grey.shade600),
              const SizedBox(height: 6),
              Text(
                fileName,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),

              /// ⬇ DOWNLOAD BUTTON
              GestureDetector(
                onTap: () => _downloadFile(fileUrl, fileName),
                child: const Icon(
                  Icons.download,
                  size: 20,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  Widget _imageItem({required String fileName, required String imagePath}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 85,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xfff5f5f5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  imagePath,
                  width: 40,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                fileName,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        /// Delete (X)
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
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
