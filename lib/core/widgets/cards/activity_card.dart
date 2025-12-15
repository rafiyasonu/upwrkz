import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import 'rounded_card.dart';

class ActivityCard extends StatelessWidget {
  final String title;
  final String profile;
  final String message;
  final String date;
  final String timeAgo;
  final VoidCallback? onTap;

  const ActivityCard({
    super.key,
    required this.title,
    required this.profile,
    required this.message,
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
            ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: Image.asset(
                profile,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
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
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_right,
                        color: AppColors.primary,
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Message + Date
                  Row(
                    children: [
                      const Icon(Icons.work_outline,
                          size: 14, color: Colors.black54),
                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          message,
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

                  const SizedBox(height: 6),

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
