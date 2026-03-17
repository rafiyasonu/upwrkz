import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import 'rounded_card.dart';

class MyContractCard extends StatelessWidget {
  final String title;
  final String date;
  final String budget;

  final String approvalStatus;
  final Color approvalBg;
  final Color approvalText;

  final String progressStatus;
  final Color progressBg;
  final Color progressText;

  final VoidCallback? onTap;

  const MyContractCard({
    super.key,
    required this.title,
    required this.date,
    required this.budget,
    required this.approvalStatus,
    required this.approvalBg,
    required this.approvalText,
    required this.progressStatus,
    required this.progressBg,
    required this.progressText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Stack(
          children: [

            /// MAIN CONTENT
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// DATE
                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 4),

                  /// TITLE
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                ],
              ),
            ),

            /// PROGRESS STATUS (TOP RIGHT CORNER)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: progressBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  progressStatus,
                  style: TextStyle(
                    fontSize: 12,
                    color: progressText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}