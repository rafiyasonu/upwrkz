import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

class ProposalCard extends StatelessWidget {
  final String title;
  final String posted;
  final String date;
  final String tag1;
  final Color tag1Bg;
  final Color tag1Color;
  final String tag2;
  final Color tag2Bg;
  final Color tag2Color;

  final bool hasSubmittedProposal;
  final VoidCallback? onTap;
  final VoidCallback? onSendProposal;
  final bool isHired;

  // New optional fields
  final String? bidAmount;
  final String? budget;

  const ProposalCard({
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
    required this.hasSubmittedProposal,
    this.onTap,
    this.onSendProposal,
    required this.isHired,
    this.bidAmount,
    this.budget,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top Row: Posted Date & Status Badge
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
                      posted,
                      style: const TextStyle(
                        color: Colors.black38,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: tag2Bg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: tag2Color.withOpacity(0.2)),
                  ),
                  child: Text(
                    tag2,
                    style: TextStyle(
                      color: tag2Color,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            /// Title
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: Color(0xFF111827),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  /// Job Type
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tag1Bg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: tag1Color.withOpacity(0.2)),
                    ),
                    child: Text(
                      tag1,
                      style: TextStyle(
                        color: tag1Color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  /// Bid Amount
                  if (bidAmount != null && bidAmount!.isNotEmpty) ...[
                    const SizedBox(width: 8),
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
                      child: Text(
                        "Bid Amount: \$${double.tryParse(bidAmount!)?.toStringAsFixed(2) ?? bidAmount}",
                        style: const TextStyle(
                          color: Color(0xFF6D28D9),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],

                  /// Project Budget
                  if (budget != null &&
                      budget!.isNotEmpty &&
                      budget != "null") ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFDBEAFE)),
                      ),
                      child: Text(
                        "Budget: \$${double.tryParse(budget!)?.toStringAsFixed(2) ?? budget}",
                        style: const TextStyle(
                          color: Color(0xFF1D4ED8),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 12),

            /// Bottom Row: Bid Date & Navigation Link
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      size: 14,
                      color: Colors.black38,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "Submitted: $date",
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Row(
                  children: [
                    Text(
                      "View Details",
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
