import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/features/contract/data/models/overview_model.dart' as ov;

import '../../../Utils/auth_user.dart';
import '../../../core/localization/t.dart';
import '../../../features/chatboat/data/models/chat_message_model.dart';
import '../../../features/chatboat/services/chat_attachment_service.dart';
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
  bool _isUploading = false;
  final AuthUser _auth = AuthUser();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final PusherChannelsFlutter _pusher = PusherChannelsFlutter.getInstance();

  PusherChannel? _channel;
  bool _pusherInitialized = false;

  ChatApiResponse? chatResponse;
  List<ChatMessage> messages = [];

  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  int _page = 1;
  bool _hasMore = true;
  bool _loadingMore = false;

  ov.ContractDetails? contract;
  String? memberType;
  bool isOwner = false;

  String get chatroomId => chatResponse!.data.activeChat.conversationsId;

  String? get myUserId => userSession.memberId;

  Future<void> _openFile(String url) async {
    final uri = Uri.parse(url);

    try {
      // First try normal launch
      final launched = await launchUrl(uri, mode: LaunchMode.platformDefault);

      if (!launched) {
        // Fallback to external browser
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("❌ URL open failed: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t('unable_to_open_file', fallback: 'Unable to open file'),
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    _init();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreMessages();
    }
  }

  Future<void> _loadMemberType() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        memberType = prefs.getString('member_type');
      });
    }
  }

  Future<void> _fetchOverview() async {
    final response = await _auth.callApi(
      method: "GET",
      api: "/workroom/overview",
      extraQuery: {"contract_id": widget.contractId},
    );

    if (response != null && response['status'] == 1) {
      final parsed = ov.WorkroomOverviewResponse.fromJson(response);

      if (mounted) {
        setState(() {
          contract = parsed.data?.contractDetails;
          isOwner = parsed.data?.isOwner == 1;
        });
      }
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return "?";
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    if (parts[0].length >= 2) {
      return parts[0].substring(0, 2).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  Future<void> _init() async {
    _loadMemberType();
    _fetchOverview();
    await _loadChatMeta();
    await _loadMessages();
    await _initPusher();

    setState(() {
      _loading = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    if (_channel != null && chatResponse != null) {
      _pusher.unsubscribe(channelName: chatroomId);
    }
    _pusher.disconnect();

    _controller.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadChatMeta() async {
    final res = await _auth.callApi(
      method: "GET",
      api: "/workroom/message",
      data: {"contract_id": widget.contractId},
    );

    chatResponse = ChatApiResponse.fromJson(res);
  }

  Future<void> _loadMessages() async {
    if (chatResponse == null) return;

    _page = 1;
    _hasMore = true;
    _loadingMore = false;

    final res = await _auth.callApi(
      method: "GET",
      api: "/user/message_list",
      data: {
        "chatroom": chatroomId,
        "page": "1", // ✅ string
      },
    );

    if (res == null || res["status"] != 1) return;

    final List list = res["response"]?["data"]?["all_mesages"] ?? [];

    messages = list.map((e) => ChatMessage.fromApi(e, myUserId ?? "")).toList();

    if (messages.length < 10) {
      _hasMore = false;
    }

    setState(() {});
    _scrollToBottom();
  }

  Future<void> _loadMoreMessages() async {
    if (_loadingMore || !_hasMore || chatResponse == null) return;

    setState(() {
      _loadingMore = true;
    });

    final nextPage = _page + 1;

    final res = await _auth.callApi(
      method: "GET",
      api: "/user/message_list",
      data: {"chatroom": chatroomId, "page": nextPage.toString()},
    );

    if (res == null || res["status"] != 1) {
      setState(() {
        _loadingMore = false;
      });
      return;
    }

    final List list = res["response"]?["data"]?["all_mesages"] ?? [];

    if (list.isEmpty) {
      setState(() {
        _hasMore = false;
        _loadingMore = false;
      });
      return;
    }

    final List<ChatMessage> newMessages = list
        .map((e) => ChatMessage.fromApi(e, myUserId ?? ""))
        .toList();

    setState(() {
      messages.addAll(newMessages);
      _page = nextPage;
      _loadingMore = false;
      if (newMessages.length < 10) {
        _hasMore = false;
      }
    });
  }

  Future<void> _initPusher() async {
    if (_pusherInitialized) return;

    await _pusher.init(apiKey: "12e85646f71c57acb78a", cluster: "ap2");

    await _pusher.connect();
    _pusherInitialized = true;

    _channel = await _pusher.subscribe(
      channelName: chatroomId,
      onEvent: (event) {
        if (event.data == null) return;

        final Map<String, dynamic> pusherData = jsonDecode(event.data!);

        if (pusherData["roomid"].toString() != chatroomId) return;

        final messageId = pusherData["message_id"].toString();
        if (messages.any((m) => m.id == messageId)) return;

        // Map Pusher keys to API keys for fromApi factory
        final Map<String, dynamic> mappedData = {
          ...pusherData,
          "sender_id": pusherData["senderid"],
          "sending_date": pusherData["created_datetime"],
        };

        final msg = ChatMessage.fromApi(mappedData, myUserId ?? "");

        setState(() => messages.insert(0, msg));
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
        "pushtarget": "1",
      },
    );
  }

  Widget _buildProfileCard() {
    if (contract == null) return const SizedBox();

    final String profileName;
    final String profileRole; // "Client" or "Freelancer"
    final String? profileLogo;
    final String avgRatingStr;

    if (memberType == 'F') {
      // I am a freelancer, show employer (owner)
      profileName = contract!.owner.organizationName.isNotEmpty
          ? contract!.owner.organizationName
          : contract!.owner.memberName;
      profileRole = "Client";
      profileLogo = contract!.owner.logo;
      avgRatingStr = contract!.owner.statistics?.avgRating ?? "0.0";
    } else {
      // I am an employer, show freelancer (contractor)
      profileName = contract!.contractor.memberName;
      profileRole = "Freelancer";
      profileLogo = contract!.contractor.logo;
      avgRatingStr = contract!.contractor.avgRating;
    }

    final double avgRating = double.tryParse(avgRatingStr) ?? 0.0;
    final String ratingDisplay = avgRating > 0
        ? avgRating.toStringAsFixed(1)
        : "0.0";

    final String statusText;
    final Color statusBg;
    final Color statusTextColor;

    if (contract!.isContractEnded == "1") {
      statusText = "Completed";
      statusBg = const Color(0xFFE0F7FA);
      statusTextColor = const Color(0xFF00838F);
    } else if (contract!.isPause == "1") {
      statusText = "Paused";
      statusBg = const Color(0xFFFFF3E0);
      statusTextColor = const Color(0xFFEF6C00);
    } else {
      statusText = "In Progress";
      statusBg = const Color(0xFFE8F5E9);
      statusTextColor = const Color(0xFF2E7D32);
    }

    // Calculate completion percentage
    double progressPercent = 0.0;
    if (contract!.isContractEnded == "1") {
      progressPercent = 1.0;
    } else {
      if (contract!.milestones.isNotEmpty) {
        double totalAmount = 0.0;
        double approvedAmount = 0.0;
        for (var m in contract!.milestones) {
          double amt = double.tryParse(m.amount) ?? 0.0;
          totalAmount += amt;
          if (m.isApproved) {
            approvedAmount += amt;
          }
        }
        if (totalAmount > 0) {
          progressPercent = approvedAmount / totalAmount;
        }
      }
    }
    final int progressDisplay = (progressPercent * 100).toInt();

    // Calculate days left
    String daysLeftText = "";
    if (contract!.isContractEnded == "1") {
      daysLeftText = "Ended";
    } else {
      DateTime? endDate;
      if (contract!.contractEndDate != null &&
          contract!.contractEndDate.toString().isNotEmpty) {
        endDate = DateTime.tryParse(contract!.contractEndDate.toString());
      }
      if (endDate == null && contract!.milestones.isNotEmpty) {
        for (var m in contract!.milestones) {
          DateTime? mDate = DateTime.tryParse(m.dueDate);
          if (mDate != null) {
            if (endDate == null || mDate.isAfter(endDate)) {
              endDate = mDate;
            }
          }
        }
      }
      if (endDate != null) {
        final difference = endDate.difference(DateTime.now()).inDays;
        if (difference > 0) {
          daysLeftText = "$difference Days Left";
        } else if (difference == 0) {
          daysLeftText = "Ends Today";
        } else {
          daysLeftText = "${difference.abs()} Days Overdue";
        }
      } else {
        daysLeftText = "No Deadline";
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 15, top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Avatar, Details, Status Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar with online status dot
              Stack(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor:
                        (profileLogo != null && profileLogo.isNotEmpty)
                        ? Colors.grey[200]
                        : const Color(0xFFE8F5E9),
                    backgroundImage:
                        (profileLogo != null && profileLogo.isNotEmpty)
                        ? NetworkImage(profileLogo)
                        : null,
                    child: (profileLogo != null && profileLogo.isNotEmpty)
                        ? null
                        : Text(
                            _getInitials(profileName),
                            style: const TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: -1,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              // Details (Role, Name, Rating badge)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profileRole,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profileName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E50),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                color: Color(0xFF2E7D32),
                                size: 12,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                ratingDisplay,
                                style: const TextStyle(
                                  color: Color(0xFF2E7D32),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Status badge
              Container(
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Bottom row: completion % + progress bar + days left
          Row(
            children: [
              // Completion percent column
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$progressDisplay%",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const Text(
                    "Complete",
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              // Linear progress indicator
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: progressPercent,
                    backgroundColor: Colors.grey[200],
                    color: const Color(0xFF2E7D32),
                    minHeight: 7,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Remaining days indicator
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    color: Colors.grey[600],
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    daysLeftText,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || chatResponse == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsetsGeometry.fromSTEB(0, 20, 0, 0),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (contract != null) ...[
          _buildProfileCard(),
          const SizedBox(height: 0),
        ],
        Container(
          height:
              MediaQuery.of(context).size.height *
              (contract != null ? 0.63 : 0.78),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200, width: 1),
          ),
          child: _messagesView(),
        ),
      ],
    );
  }

  Widget _messagesView() {
    final activeChat = chatResponse!.data.activeChat;
    final filteredMessages = _isSearching && _searchController.text.isNotEmpty
        ? messages
              .where(
                (msg) => msg.message.toLowerCase().contains(
                  _searchController.text.toLowerCase(),
                ),
              )
              .toList()
        : messages;

    return Column(
      children: [
        /// 🔹 MESSAGE BOARD HEADER
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(bottom: BorderSide(color: Color(0xffE5E7EB))),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
          child: _isSearching
              ? Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black54),
                      onPressed: () {
                        setState(() {
                          _isSearching = false;
                          _searchController.clear();
                        });
                      },
                    ),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        cursorHeight: 19,
                        cursorColor: Colors.grey,
                        decoration: InputDecoration(
                          hintText: t(
                            'search_messages',
                            fallback: 'Search messages...',
                          ),
                          border: InputBorder.none,
                          hintStyle: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        style: const TextStyle(fontSize: 14),
                        onChanged: (val) {
                          setState(() {});
                        },
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear, color: Colors.black54),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                          });
                        },
                      ),
                  ],
                )
              : Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundImage: activeChat.avatar.isNotEmpty
                          ? NetworkImage(activeChat.avatar)
                          : const AssetImage("assets/images/profileimg.png")
                                as ImageProvider,
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activeChat.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          activeChat.onlineStatus
                              ? t('online', fallback: 'Online')
                              : t('offline', fallback: 'Offline'),
                          style: TextStyle(
                            fontSize: 11,
                            color: activeChat.onlineStatus
                                ? Colors.green
                                : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.search, color: Colors.black54),
                      onPressed: () {
                        setState(() {
                          _isSearching = true;
                        });
                      },
                    ),
                  ],
                ),
        ),

        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            reverse: true,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
            itemCount:
                filteredMessages.length +
                (_isUploading ? 1 : 0) +
                (_loadingMore ? 1 : 0),
            itemBuilder: (_, i) {
              int msgIndex = i;

              if (_isUploading) {
                if (i == 0) {
                  return _uploadingIndicator();
                }
                msgIndex = i - 1;
              }

              if (_loadingMore) {
                final lastIndex =
                    filteredMessages.length + (_isUploading ? 1 : 0);
                if (i == lastIndex) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  );
                }
              }

              return ChatBubble(
                message: filteredMessages[msgIndex],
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
            borderRadius: BorderRadius.circular(16),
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
    final result = await FilePicker.platform.pickFiles(allowMultiple: false);
    if (result == null) return;

    final file = File(result.files.single.path!);

    setState(() {
      _isUploading = true;
    });
    _scrollToBottom();

    try {
      // 1. Upload the file
      final service = ChatAttachmentService();
      final attachmentData = await service.uploadAttachment(file);

      if (attachmentData != null) {
        // 2. Send the message with attachment data
        await _sendAttachmentMessage(attachmentData);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                t(
                  'failed_to_upload_attachment',
                  fallback: 'Failed to upload attachment',
                ),
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Failed to upload attachment: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _sendAttachmentMessage(
    Map<String, dynamic> attachmentData,
  ) async {
    await _auth.callApi(
      method: "POST",
      api: "/user/sendmessage",
      data: {
        "parent_id": "0",
        "channel_id": chatroomId,
        "message": "",
        "attachment": jsonEncode(attachmentData),
      },
    );
    // The UI will be updated via Pusher event
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _uploadingIndicator() {
    return Align(
      alignment: Alignment.centerRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xffd9fdd3),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.zero,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(1, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  t('sending_attachment', fallback: 'Sending attachment...'),
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
