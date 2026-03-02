import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

class ChatListItem extends StatelessWidget {
  final String name;
  final String profileUrl;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final bool hasUnread;
  final String projectName;
  final bool hasAttachment;
  final bool isImageAttachment;
  final VoidCallback onTap;


  const ChatListItem({
    Key? key,
    required this.name,
    required this.profileUrl,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
    required this.hasUnread,
    required this.projectName,
    required this.hasAttachment,
    required this.isImageAttachment,
    required this.onTap,

  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
        color: hasUnread ? AppColors.backgroundColor : Colors.white,
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(profileUrl),
                ),

                // 🔵 ONLINE / OFFLINE DOT
                // Positioned(
                //   bottom: 0,
                //   right: 0,
                //   child: Container(
                //     height: 10,
                //     width: 10,
                //     decoration: BoxDecoration(
                //       color: isOnline ? Colors.green : Colors.grey,
                //       shape: BoxShape.circle,
                //       border: Border.all(
                //         color: Colors.white,
                //         width: 1.5,
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Name + unread count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (unreadCount > 0)
                        CircleAvatar(
                          radius: 8,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            unreadCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                    ],
                  ),

                  /// Project name + time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (projectName.isNotEmpty)
                        Expanded(
                          child: Padding(
                            padding:
                            const EdgeInsets.only(top: 1, bottom: 4),
                            child: Text(
                              projectName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                        ),
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),

                  /// Last message / attachment
                  Row(
                    children: [
                      if (hasAttachment) ...[
                        Icon(
                          isImageAttachment
                              ? Icons.image
                              : Icons.attach_file,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isImageAttachment ? "Image" : "Attachment",
                          style: TextStyle(
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ] else
                        Expanded(
                          child: Text(
                            lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
