import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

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

  final bool? isHourly;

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
    this.isHourly,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top Row: Date & Status Badges
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 13,
                      color: Colors.black26,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      date,
                      style: const TextStyle(
                        color: Colors.black38,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (approvalStatus.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: approvalBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: approvalText.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          approvalStatus,
                          style: TextStyle(
                            color: approvalText,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: progressBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: progressText.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        progressStatus,
                        style: TextStyle(
                          color: progressText,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            /// Title
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 10),

            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 12),

            /// Bottom Row: Budget & View Details Link
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (budget.isNotEmpty && budget != "null")
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F3FF),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE9D5FF)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.payments_outlined,
                              size: 13,
                              color: Color(0xFF6D28D9),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              budget,
                              style: const TextStyle(
                                color: Color(0xFF6D28D9),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (isHourly != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isHourly!
                              ? const Color(0xFFE0F2FE)
                              : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color:
                                (isHourly!
                                        ? const Color(0xFF0369A1)
                                        : const Color(0xFFB45309))
                                    .withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          isHourly! ? "Hourly" : "Fixed",
                          style: TextStyle(
                            color: isHourly!
                                ? const Color(0xFF0369A1)
                                : const Color(0xFFB45309),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const Row(
                  children: [
                    Text(
                      "Workroom",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 10,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
