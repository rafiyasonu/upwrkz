class Conversation {
  final String chatroomId;
  final String otherUserName;
  final String otherUserLogo;
  final String lastMessage;
  final String lastMessageTime;

  Conversation({
    required this.chatroomId,
    required this.otherUserName,
    required this.otherUserLogo,
    required this.lastMessage,
    required this.lastMessageTime,
  });

  factory Conversation.fromJson(
      Map<String, dynamic> json, String myUserId) {

    // Find the OTHER user
    final users = json["users"] as List;
    final otherUser = users.firstWhere(
          (u) => u["member_id"].toString() != myUserId,
    );

    final lastMsg = json["last_message"] ?? {};

    return Conversation(
      chatroomId: json["chatroom_id"] ?? "",
      otherUserName: otherUser["name"] ?? "",
      otherUserLogo: otherUser["avatar"] ?? "",
      lastMessage: lastMsg["message"] ?? "",
      lastMessageTime: lastMsg["sending_date"] ?? "",
    );
  }
}