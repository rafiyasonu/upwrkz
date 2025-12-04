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
      onTap: onTap,   // ✅ Now card is clickable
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_right, color: AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Message + icon
                  Row(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.work_outline,
                              size: 14, color: Colors.black54),
                          const SizedBox(width: 6),
                          Text(
                            message,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 15),

                      // Date + icon
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined,
                              size: 14, color: Colors.black54),
                          const SizedBox(width: 6),
                          Text(
                            date,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Time ago + icon
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 15, color: Colors.black45),
                      const SizedBox(width: 6),
                      Text(
                        timeAgo,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black45,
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
