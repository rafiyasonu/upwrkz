import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import 'rounded_card.dart';
import 'status_chip.dart';

class BidCard extends StatelessWidget {
  final String title;
  final String posted;
  final String date;
  final String tag1;
  final Color tag1Bg;
  final Color tag1Color;
  final String tag2;
  final Color tag2Bg;
  final Color tag2Color;

  /// 👇 ADD THIS
  final VoidCallback? onTap;

  const BidCard({
    super.key,
    required this.title,
    required this.posted,
    required this.date,
    required this.tag1,
    required this.tag1Bg,
    required this.tag1Color,
    required this.tag2,
    required this.tag2Bg,
    required this.tag2Color,
    this.onTap, // 👈 add
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap, // 👈 handle tap
      borderRadius: BorderRadius.circular(12), // match RoundedCard radius
      child: RoundedCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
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
            Row(
              children: [
                const Icon(
                  Icons.schedule,
                  color: Colors.black54,
                  size: 13,
                ),
                const SizedBox(width: 3),
                Text(
                  posted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),

            const SizedBox(height: 4),
            Row(
              children: [
                const Text(
                  'Date: ',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Row(
              children: [
                StatusChip(
                  label: tag1,
                  bgColor: tag1Bg,
                  textColor: tag1Color,
                ),
                const SizedBox(width: 10),
                StatusChip(
                  label: tag2,
                  bgColor: tag2Bg,
                  textColor: tag2Color,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
