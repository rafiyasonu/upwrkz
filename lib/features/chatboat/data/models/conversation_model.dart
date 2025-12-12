class Conversation {
  final String conversationId;
  final String chatroomId;
  final int unread;
  final String lastMessage;
  final String lastMessageTime;
  final String otherUserId;
  final String otherUserName;
  final String otherUserLogo;

  Conversation({
    required this.conversationId,
    required this.chatroomId,
    required this.unread,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.otherUserId,
    required this.otherUserName,
    required this.otherUserLogo,
  });

  factory Conversation.fromJson(Map<String, dynamic> json, String myUserId) {
    // --- Safe users list ---
    final users = (json["users"] as List? ?? []);

    Map<String, dynamic> other = {
      "user_id": "",
      "name": "",
      "logo": "",
    };

    if (users.isNotEmpty) {
      other = users.firstWhere(
            (u) => u["user_id"]?.toString() != myUserId,
        orElse: () => {
          "user_id": "",
          "name": "",
          "logo": "",
        },
      );
    }

    // --- Safe last_message ---
    final last = json["last_message"] ?? {};

    return Conversation(
      conversationId: json["conversations_id"]?.toString() ?? "",
      chatroomId: json["chatroom_id"]?.toString() ?? "",
      unread: int.tryParse(json["unread_message"]?.toString() ?? "0") ?? 0,
      lastMessage: last["message"]?.toString() ?? "",
      lastMessageTime: last["sending_date"]?.toString() ?? "",
      otherUserId: other["user_id"]?.toString() ?? "",
      otherUserName: other["name"]?.toString() ?? "",
      otherUserLogo: other["logo"]?.toString() ?? "",
    );
  }
}
