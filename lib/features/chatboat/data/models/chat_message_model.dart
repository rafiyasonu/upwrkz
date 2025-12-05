class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String message;
  final DateTime timestamp;
  final bool isMe;
  final bool isRead;
  final bool isImage;
  final String? imageUrl;
  final bool isFile;
  final String? fileName;
  final String? fileUrl;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
    required this.isMe,
    this.isRead = false,
    this.isImage = false,
    this.imageUrl,
    this.isFile = false,
    this.fileName,
    this.fileUrl,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      senderId: json['senderId'],
      receiverId: json['receiverId'],
      message: json['message'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
      isMe: json['isMe'] ?? false,
      isRead: json['isRead'] ?? false,
      isImage: json['isImage'] ?? false,
      imageUrl: json['imageUrl'],
      isFile: json['isFile'] ?? false,
      fileName: json['fileName'],
      fileUrl: json['fileUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'isMe': isMe,
      'isRead': isRead,
      'isImage': isImage,
      'imageUrl': imageUrl,
      'isFile': isFile,
      'fileName': fileName,
      'fileUrl': fileUrl,
    };
  }
}
