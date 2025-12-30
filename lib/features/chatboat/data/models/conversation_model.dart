class Conversation {
  final String chatroomId;
  final String otherUserName;
  final String otherUserLogo;

  // 🔥 MUST be mutable for live updates
  String lastMessage;
  String lastMessageTime;

  int unreadCount;
  bool hasUnread;

  Conversation({
    required this.chatroomId,
    required this.otherUserName,
    required this.otherUserLogo,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
    this.hasUnread = false,
  });

  factory Conversation.fromJson(
      Map<String, dynamic> json,
      String myUserId,
      ) {
    final List users = json['users'] ?? [];

    /// ✅ Find other user (not logged-in user)
    Map<String, dynamic> otherUser = {};

    for (final user in users) {
      if (user['member_id']?.toString() != myUserId) {
        otherUser = user;
        break;
      }
    }

    /// Fallback safety
    if (otherUser.isEmpty && users.isNotEmpty) {
      otherUser = users.first;
    }

    final lastMsg = json['last_message'] ?? {};

    return Conversation(
      chatroomId: json['chatroom_id']?.toString() ?? '',
      otherUserName: otherUser['name']?.toString() ?? 'Unknown',
      otherUserLogo: otherUser['avatar']?.toString() ?? '',
      lastMessage: lastMsg['message']?.toString() ?? '',
      lastMessageTime: lastMsg['sending_date']?.toString() ?? '',
    );
  }
}