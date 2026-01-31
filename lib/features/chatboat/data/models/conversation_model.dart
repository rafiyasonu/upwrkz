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

    /// ✅ Find other user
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

    return Conversation(
      chatroomId: json['chatroom_id']?.toString() ?? '',
      otherUserName: otherUser['name']?.toString() ?? 'Unknown',
      otherUserLogo: otherUser['avatar']?.toString() ?? '',
      lastMessage: lastMsg['message']?.toString() ?? '',
      lastMessageTime: lastMsg['sending_date']?.toString() ?? '',
      projectName: json['project_name']?.toString() ?? '',

      /// ✅ attachment handling
      hasAttachment: attachment != null,
      isImageAttachment: attachment?['is_image'] == true,

      unreadCount: int.tryParse(
        json['unread_message']?.toString() ?? '0',
      ) ??
          0,
      hasUnread:
      (int.tryParse(json['unread_message']?.toString() ?? '0') ?? 0) > 0,
    );
  }
}
