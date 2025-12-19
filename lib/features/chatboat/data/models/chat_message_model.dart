class ChatMessage {
  final String id;
  final String senderId;
  final String message;
  final DateTime timestamp;
  final bool isMe;

  final String? attachmentUrl;
  final String? fileName;
  final bool isImage;
  final bool isFile;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.message,
    required this.timestamp,
    required this.isMe,
    this.attachmentUrl,
    this.fileName,
    this.isImage = false,
    this.isFile = false,
    this.isRead = false,
  });

  factory ChatMessage.fromApi(
      Map<String, dynamic> json, String myUserId) {

    final attachment = json["attachment"];
    final hasAttachment = attachment != null;
    final isImage = hasAttachment && attachment["is_image"] == true;

    return ChatMessage(
      id: json["message_id"].toString(),
      senderId: json["sender_id"].toString(),
      message: json["message"] ?? "",
      timestamp: DateTime.parse(json["sending_date"]),
      isMe: json["sender_id"].toString() == myUserId,

      attachmentUrl:
      hasAttachment ? attachment["file_url"] : null,

      fileName:
      hasAttachment ? attachment["display_name"] : null,

      isImage: isImage,
      isFile: hasAttachment && !isImage,
      isRead: json["is_read"] == "1",
    );
  }

  /// 🔹 Used by ChatBubble
  String? get imageUrl => isImage ? attachmentUrl : null;
}