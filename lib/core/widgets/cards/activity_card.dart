import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import 'rounded_card.dart';

class ActivityCard extends StatelessWidget {
  final String title;
  final String senderName;
  final String date;
  final String timeAgo;
  final VoidCallback? onTap;

  const ActivityCard({
    super.key,
    required this.title,
    required this.senderName,
    required this.date,
    required this.timeAgo,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: RoundedCard(
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getAvatarColor(senderName),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                _getInitial(senderName),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + arrow
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_right,
                        color: AppColors.primary,
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // Message + Date
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 14, color: Colors.black54),
                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          senderName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ),

                      const SizedBox(width: 15),

                      const Icon(Icons.calendar_today_outlined,
                          size: 14, color: Colors.black54),
                      const SizedBox(width: 6),

                      Text(
                        date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // Time ago
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 15, color: Colors.black45),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          timeAgo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black45,
                          ),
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

Color _getAvatarColor(String name) {
  final colors = [
    Colors.blue.shade100,
    Colors.green.shade100,
    Colors.orange.shade100,
    Colors.purple.shade100,
    Colors.teal.shade100,
    Colors.indigo.shade100,
    Colors.red.shade100,
  ];

  final index = name.isNotEmpty ? name.codeUnitAt(0) % colors.length : 0;
  return colors[index];
}

String _getInitial(String name) {
  return name.isNotEmpty ? name[0].toUpperCase() : '';
}
