import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import 'rounded_card.dart';
import 'status_chip.dart';

class ContractCard extends StatelessWidget {
  final String title;
  final String budget;
  final String date;

  /// APPROVAL STATUS
  final String approvalStatus;
  final Color approvalBg;
  final Color approvalText;

  /// PROGRESS STATUS
  final String progressStatus;
  final Color progressBg;
  final Color progressText;

  final VoidCallback? onTap;

  const ContractCard({
    super.key,
    required this.title,
    required this.budget,
    required this.date,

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
      child: RoundedCard(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// TITLE + ARROW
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

              /// BUDGET + DATE
              Text(
                "Budget: $budget, Date: $date",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 10),

              /// STATUS BADGES
              Row(
                children: [
                  StatusChip(
                    label: approvalStatus,
                    bgColor: approvalBg,
                    textColor: approvalText,
                  ),
                  const SizedBox(width: 8),
                  StatusChip(
                    label: progressStatus,
                    bgColor: progressBg,
                    textColor: progressText,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
