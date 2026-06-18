import 'package:flutter/material.dart';
import '../../../features/chatboat/data/models/chat_message_model.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final Future<void> Function(String url) onDownload;
  final void Function(ChatMessage message)? onDelete;
  final void Function(ChatMessage message)? onReply; // 👈 ADD

  const ChatBubble({
    super.key,
    required this.message,
    required this.onDownload,
    this.onDelete,
    this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () {
          showModalBottomSheet(
            context: context,
            builder: (_) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🔁 REPLY OPTION (for all messages)
                  ListTile(
                    leading: const Icon(Icons.reply),
                    title: const Text('Reply'),
                    onTap: () {
                      Navigator.pop(context);
                      onReply?.call(message);
                    },
                  ),

                  // 🗑️ DELETE (only my messages, not deleted)
                  if (isMe && !message.isDeleted && onDelete != null)
                    ListTile(
                      leading:
                      const Icon(Icons.delete, color: Colors.red),
                      title: const Text('Delete message'),
                      onTap: () {
                        Navigator.pop(context);
                        onDelete!(message);
                      },
                    ),
                ],
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // 🔹 CHAT BUBBLE
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              padding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xffd9fdd3) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(12),
                  topRight: const Radius.circular(12),
                  bottomLeft:
                  isMe ? const Radius.circular(12) : Radius.zero,
                  bottomRight:
                  isMe ? Radius.zero : const Radius.circular(12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(1, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  /// 🔁 REPLIED MESSAGE PREVIEW
                  if (message.parentMessage != null)
                    Container(
                      padding: const EdgeInsets.all(6),
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(6),
                        border: Border(
                          left: BorderSide(
                            color: Colors.green.shade700,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Text(
                        message.parentMessage!.message.isNotEmpty
                            ? message.parentMessage!.message
                            : "Attachment",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),

                  /// 🗑️ DELETED MESSAGE
                  if (message.isDeleted && message.message.isNotEmpty)
                    Text(
                      message.message,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black,
                        fontStyle: FontStyle.italic,
                      ),
                    ),

                  /// 🖼 IMAGE
                  if (!message.isDeleted &&
                      message.attachmentUrl != null &&
                      message.isImage) ...[
                    GestureDetector(
                      onTap: () {
                        onDownload(message.attachmentUrl!);
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          message.attachmentUrl!,
                          width: 180,
                          height: 180,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              width: 180,
                              height: 180,
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 180,
                              height: 180,
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],

                  /// 📄 FILE
                  if (!message.isDeleted &&
                      message.attachmentUrl != null &&
                      message.isFile) ...[
                    GestureDetector(
                      onTap: () {
                        onDownload(message.attachmentUrl!);
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.insert_drive_file, size: 20),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 160,
                            child: Text(
                              message.fileName ?? "Attachment",
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration:
                                TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],

                  /// 💬 TEXT MESSAGE
                  if (!message.isDeleted && message.message.isNotEmpty)
                    Text(
                      message.message,
                      style: const TextStyle(fontSize: 15),
                    ),
                ],
              ),
            ),

            // 🔹 TIMESTAMP
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              child: Text(
                _formatTime(message.timestamp),
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return "$hour:$minute $period";
  }
}
