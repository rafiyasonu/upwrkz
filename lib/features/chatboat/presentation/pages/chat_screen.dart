import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:media_store_plus/media_store_platform_interface.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/chatboat/chat_bubble.dart';
import '../../../../core/widgets/chatboat/chat_input_field.dart';

import '../../data/models/chat_message_model.dart';
import '../../services/chat_attachment_service.dart';

class ChatScreen extends StatefulWidget {
  final String name;
  final String profileUrl;
  final String chatroomId; // example: 86
  final String myUserId;

  const ChatScreen({
    super.key,
    required this.name,
    required this.profileUrl,
    required this.chatroomId,
    required this.myUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final PusherChannelsFlutter _pusher =
  PusherChannelsFlutter.getInstance();

  PusherChannel? _channel;
  bool _pusherInitialized = false;

  List<ChatMessage> messages = [];

  Future<void> _downloadFile(String url, String fileName) async {
    try {

      // 2️⃣ Download bytes
      final response = await Dio().get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );

      // 3️⃣ Write to temp file
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(response.data!);

      // 4️⃣ Save to Downloads
      await MediaStorePlatform.instance.saveFile(
        tempFilePath: file.path,
        fileName: fileName,
        dirType: DirType.download,
        dirName: DirName.download,
        relativePath: "Upwrkz", // subfolder inside Downloads
      );


      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saved to Downloads")),
      );
    } catch (e) {
      debugPrint("❌ Download error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Download failed")),
      );
    }
  }

  // ---------------- FETCH MESSAGES ---------------- //
  Future<void> loadMessages() async {
    final uri = Uri.parse(
      "https://upwrkz.com/app/user/message_list",
    ).replace(queryParameters: {
      "originatesoft_lang": "en",
      "member_id": widget.myUserId,
      "chatroom": widget.chatroomId,
      "page": "1",
    });
    print('my user id: ${widget.myUserId}');

    final response = await http.get(uri);
    if (response.statusCode != 200) return;

    final body = jsonDecode(response.body);
    final List list =
        body["response"]["data"]["all_mesages"] ?? [];

    messages = list
        .map((e) => ChatMessage.fromApi(e, widget.myUserId))
        .toList()
        .reversed
        .toList();

    setState(() {});
    scrollToBottom();
  }

  // ---------------- PUSHER ---------------- //
  Future<void> initPusherAndSubscribe() async {
    if (_pusherInitialized) return;

    await _pusher.init(
      apiKey: "12e85646f71c57acb78a",
      cluster: "ap2",
      onConnectionStateChange: (c, p) {
        debugPrint("🟢 Pusher: $p → $c");
      },
      onError: (msg, code, e) {
        debugPrint("❌ Pusher error: $msg ($code)");
      },
    );

    await _pusher.connect();
    _pusherInitialized = true;

    final channelName = widget.chatroomId; // ✅ already "channel_room_86"
    debugPrint("📡 Subscribing to $channelName");

    _channel = await _pusher.subscribe(
      channelName: channelName,
      onEvent: (event) {
        if (event.data == null) return;

        debugPrint("📥 PUSHER EVENT: ${event.data}");

        final Map<String, dynamic> data =
        jsonDecode(event.data!);

        // ✅ Safety: ensure correct room
        if (data["roomid"] != channelName) return;

        final String messageId =
        data["message_id"].toString();

        // ✅ Prevent duplicates (important!)
        if (messages.any((m) => m.id == messageId)) return;

        final bool isMe =
            data["senderid"].toString() == widget.myUserId;

        final ChatMessage message = ChatMessage(
          id: messageId,
          senderId: data["senderid"].toString(),
          message: data["message"] ?? "",
          timestamp: DateTime.parse(
            data["created_datetime"].replaceFirst(" ", "T"),
          ),
          isMe: isMe,
          attachmentUrl: data["attachment"],
          isImage: data["type"] == "IMAGE",
          isFile: data["type"] == "ATTACHMENT",
        );

        setState(() {
          messages.add(message);
        });

        scrollToBottom();
      },
    );
  }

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
    loadMessages();
    initPusherAndSubscribe();
  }

  @override
  void dispose() {
    _pusher.unsubscribe(
      channelName: widget.chatroomId,
    );
    _pusher.disconnect();

    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------- SEND MESSAGE ---------------- //
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    _controller.clear();

    final uri = Uri.parse(
      "https://upwrkz.com/app/user/sendmessage",
    ).replace(queryParameters: {
      "originatesoft_lang": "en",
      "member_id": widget.myUserId,
    });

    await http.post(
      uri,
      body: {
        "parent_id": "0",
        "channel_id": widget.chatroomId,
        "message": text,
        "attachment": "",
      },
    );
  }

  // ---------------- ATTACHMENT ---------------- //
  Future<void> pickAndUploadAttachment() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null) return;

    final file = File(result.files.single.path!);

    final temp = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: widget.myUserId,
      message: "",
      timestamp: DateTime.now(),
      isMe: true,
      isUploading: true,
    );

    setState(() => messages.add(temp));
    scrollToBottom();

    final service = ChatAttachmentService();
    final data = await service.uploadAttachment(file);

    messages.remove(temp);
    if (data == null) {
      setState(() {});
      return;
    }

    await sendAttachmentMessage(data);
  }

  Future<void> sendAttachmentMessage(
      Map<String, dynamic> attachment) async {
    final msg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: widget.myUserId,
      message: "",
      timestamp: DateTime.now(),
      isMe: true,
      attachmentUrl: attachment["file_url"],
      isImage: attachment["is_image"] == true,
      isFile: attachment["is_image"] != true,
    );

    setState(() => messages.add(msg));
    scrollToBottom();

    final uri = Uri.parse(
      "https://upwrkz.com/app/user/sendmessage",
    ).replace(queryParameters: {
      "originatesoft_lang": "en",
      "member_id": widget.myUserId,
    });

    await http.post(
      uri,
      body: {
        "parent_id": "0",
        "channel_id": widget.chatroomId,
        "message": "",
        "attachment": jsonEncode(attachment),
      },
    );
  }

  // ---------------- SCROLL ---------------- //
  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(
        _scrollController.position.maxScrollExtent,
      );
    });
  }

  // ---------------- UI ---------------- //
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(widget.profileUrl),
            ),
            const SizedBox(width: 12),
            Text(
              widget.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: messages.length,
              itemBuilder: (_, i) =>
                  ChatBubble(
                    message: messages[i],
                    onDownload: _openFile,
                  )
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
}
