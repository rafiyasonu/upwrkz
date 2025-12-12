// chat_message_model.dart
class ChatMessage {
  final String id;
  final String senderId;
  final String? receiverId;
  final String message;
  final DateTime timestamp;
  final bool isMe;

  // Optional attachment/file/image support (nullable)
  final String? attachmentUrl; // raw attachment value from API (could be null)
  final bool isImage;
  final String? imageUrl;
  final bool isFile;
  final String? fileName;

  final bool isRead;

  ChatMessage({
    required this.id,
    required this.senderId,
    this.receiverId,
    required this.message,
    required this.timestamp,
    required this.isMe,
    this.attachmentUrl,
    this.isImage = false,
    this.imageUrl,
    this.isFile = false,
    this.fileName,
    this.isRead = false,
  });

  /// Factory that parses your API response objects (message_list)
  /// Example API fields handled:
  ///  - message_id
  ///  - conversations_id
  ///  - sender_id
  ///  - sending_date
  ///  - message
  ///  - attachment (nullable)
  ///  - is_read ("0"/"1")
  factory ChatMessage.fromApi(Map<String, dynamic> json, String myUserId) {
    // attachment from API (may be null)
    final att = json['attachment'];
    // Basic guess at attachment type (API doesn't include explicit type)
    // If attachment looks like an image URL (ends with jpg/png/gif) we'll mark isImage.
    bool looksLikeImage = false;
    String? imageUrl;
    bool looksLikeFile = false;
    String? fileName;

    if (att != null && att is String && att.isNotEmpty) {
      final lower = att.toLowerCase();
      if (lower.endsWith('.jpg') || lower.endsWith('.jpeg') || lower.endsWith('.png') || lower.endsWith('.gif') || lower.contains('images') || lower.contains('upload')) {
        looksLikeImage = true;
        imageUrl = att;
      } else {
        looksLikeFile = true;
        fileName = att.split('/').isNotEmpty ? att.split('/').last : att;
      }
    }

    // Parse timestamp safely
    DateTime parsedTs;
    final rawDate = json['sending_date'] ?? json['created_at'] ?? '';
    parsedTs = DateTime.tryParse(rawDate.toString()) ?? DateTime.now();

    return ChatMessage(
      id: (json['message_id'] ?? json['id'] ?? '').toString(),
      senderId: (json['sender_id'] ?? '').toString(),
      receiverId: (json['conversations_id'] ?? json['conversation_id'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      timestamp: parsedTs,
      isMe: json['sender_id'] != null ? json['sender_id'].toString() == myUserId : false,
      attachmentUrl: att != null ? att.toString() : null,
      isImage: looksLikeImage,
      imageUrl: imageUrl,
      isFile: looksLikeFile,
      fileName: fileName,
      isRead: (json['is_read']?.toString() == '1'),
    );
  }

  /// Optional: convert back to json if you need to send locally
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message': message,
      'sending_date': timestamp.toIso8601String(),
      'attachment': attachmentUrl,
      'is_read': isRead ? '1' : '0',
    };
  }
}
