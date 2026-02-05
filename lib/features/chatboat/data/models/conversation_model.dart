class Conversation {
  final String chatroomId;
  final String otherUserName;
  final String otherUserLogo;
  String lastMessage;
  String lastMessageTime;

  /// ✅ REQUIRED fields
  final String projectName;
  bool hasAttachment;
  bool isImageAttachment;

  int unreadCount;
  bool hasUnread;

  Conversation({
    required this.chatroomId,
    required this.otherUserName,
    required this.otherUserLogo,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.projectName,
    this.hasAttachment = false,
    this.isImageAttachment = false,
    this.unreadCount = 0,
    this.hasUnread = false,
  });

  factory Conversation.fromJson(
      Map<String, dynamic> json,
      String myUserId,
      ) {
    final List users = json['users'] ?? [];

    Map<String, dynamic> otherUser = {};
    for (final user in users) {
      if (user['member_id']?.toString() != myUserId) {
        otherUser = user;
        break;
      }
    }

    if (otherUser.isEmpty && users.isNotEmpty) {
      otherUser = users.first;
    }

    final lastMsg = json['last_message'] ?? {};
    final attachment = lastMsg['attachment'];

    /// ✅ PARSE ONCE
    final int unread = int.tryParse(
      json['unread_message']?.toString() ?? '0',
    ) ??
        0;

    return Conversation(
      chatroomId: json['chatroom_id']?.toString() ?? '',
      otherUserName: otherUser['name']?.toString() ?? 'Unknown',
      otherUserLogo: otherUser['avatar']?.toString() ?? '',
      lastMessage: lastMsg['message']?.toString() ?? '',
      lastMessageTime: lastMsg['sending_date']?.toString() ?? '',
      projectName: json['project_name']?.toString() ?? '',

      hasAttachment: attachment != null,
      isImageAttachment: attachment?['is_image'] == true,

      unreadCount: unread,
      hasUnread: unread > 0,
    );
  }

}
