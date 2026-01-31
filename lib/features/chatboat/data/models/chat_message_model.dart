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
  final bool isUploading;
  bool isSending;   // 👈 ADD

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
    this.isUploading = false,
    this.isSending = false,
  });

  factory ChatMessage.fromApi(
      Map<String, dynamic> json,
      String myUserId,
      ) {
    String? attachmentUrl;
    String? fileName;
    bool isImage = false;
    bool isFile = false;

    final attachment = json["attachment"];

    if (attachment is Map<String, dynamic>) {
      // Case: attachment object
      attachmentUrl = attachment["file_url"];
      fileName = attachment["display_name"];

      isImage = attachment["is_image"] == true;
      isFile = !isImage;
    }
    else if (attachment is String && attachment.isNotEmpty) {
      // Case: attachment is direct URL
      attachmentUrl = attachment;
      isImage = attachment.toLowerCase().endsWith(".jpg") ||
          attachment.toLowerCase().endsWith(".png") ||
          attachment.toLowerCase().endsWith(".jpeg") ||
          attachment.toLowerCase().endsWith(".webp");

      isFile = !isImage;
    }

    return ChatMessage(
      id: json["message_id"].toString(),
      senderId: json["sender_id"].toString(),
      message: json["message"] ?? "",
      timestamp: DateTime.parse(json["sending_date"]),
      isMe: json["sender_id"].toString() == myUserId,
      attachmentUrl: attachmentUrl,
      fileName: fileName,
      isImage: isImage,
      isFile: isFile,
      isRead: json["is_read"] == 1 || json["is_read"] == "1",
    );
  }

  /// 🔹 Used by ChatBubble
  String? get imageUrl => isImage ? attachmentUrl : null;
}