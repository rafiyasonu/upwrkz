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

  bool isSending;

  // 🗑️ DELETE SUPPORT
  final bool isDeleted;

  // 🔁 REPLY SUPPORT
  final ChatMessage? parentMessage;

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
    this.isDeleted = false,
    this.parentMessage,
  });

  /// 🔁 Factory from API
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
      attachmentUrl = attachment["file_url"];
      fileName = attachment["display_name"];
      isImage = attachment["is_image"] == true;
      isFile = !isImage;
    } else if (attachment is String && attachment.isNotEmpty) {
      attachmentUrl = attachment;
      isImage = attachment.toLowerCase().endsWith(".jpg") ||
          attachment.toLowerCase().endsWith(".jpeg") ||
          attachment.toLowerCase().endsWith(".png") ||
          attachment.toLowerCase().endsWith(".webp");
      isFile = !isImage;
    }

    final bool deleted =
        json["is_deleted"] == 1 || json["is_deleted"] == "1";

    // 🔁 PARSE PARENT MESSAGE (from backend "parent")
    ChatMessage? parent;
    if (json["parent"] != null) {
      final p = json["parent"];
      parent = ChatMessage(
        id: p["message_id"].toString(),
        senderId: p["sender_id"].toString(),
        message: p["message"] ?? "",
        timestamp: DateTime.parse(
          p["sending_date"].replaceFirst(" ", "T"),
        ),
        isMe: p["sender_id"].toString() == myUserId,
        attachmentUrl: p["attachment"],
      );
    }

    return ChatMessage(
      id: json["message_id"].toString(),
      senderId: json["sender_id"].toString(),
      message: json["message"] ?? "",
      timestamp: DateTime.parse(
        json["sending_date"].replaceFirst(" ", "T"),
      ),
      isMe: json["sender_id"].toString() == myUserId,
      attachmentUrl: deleted ? null : attachmentUrl,
      fileName: deleted ? null : fileName,
      isImage: deleted ? false : isImage,
      isFile: deleted ? false : isFile,
      isRead: json["is_read"] == 1 || json["is_read"] == "1",
      isDeleted: deleted,
      parentMessage: parent,
    );
  }

  /// 🔄 copyWith for UI updates
  ChatMessage copyWith({
    String? message,
    bool? isDeleted,
    String? attachmentUrl,
    String? fileName,
    bool? isImage,
    bool? isFile,
    bool? isRead,
    bool? isUploading,
    bool? isSending,
    ChatMessage? parentMessage,
  }) {
    return ChatMessage(
      id: id,
      senderId: senderId,
      message: message ?? this.message,
      timestamp: timestamp,
      isMe: isMe,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      fileName: fileName ?? this.fileName,
      isImage: isImage ?? this.isImage,
      isFile: isFile ?? this.isFile,
      isRead: isRead ?? this.isRead,
      isUploading: isUploading ?? this.isUploading,
      isSending: isSending ?? this.isSending,
      isDeleted: isDeleted ?? this.isDeleted,
      parentMessage: parentMessage ?? this.parentMessage,
    );
  }

  /// 🔹 Used by ChatBubble
  String? get imageUrl => isImage ? attachmentUrl : null;
}
