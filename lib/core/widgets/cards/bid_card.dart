import 'package:flutter/material.dart';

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
  final bool hasSubmittedProposal;
  final String? budget;
  final String? category;
  final String? bidsCount;
  final VoidCallback? onTap;
  final VoidCallback? onSendProposal;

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
    required this.hasSubmittedProposal,
    this.budget,
    this.category,
    this.bidsCount,
    this.onTap,
    this.onSendProposal,
  });

  @override
  Widget build(BuildContext context) {
    // Dynamically choose icon and colors based on category/title
    final isDesign =
        (category?.toLowerCase().contains("design") ?? false) ||
        (title.toLowerCase().contains("design") ?? false) ||
        (title.toLowerCase().contains("ui/ux") ?? false);

    final isConstruction =
        (category?.toLowerCase().contains("construction") ?? false) ||
        (title.toLowerCase().contains("builder") ?? false) ||
        (title.toLowerCase().contains("construction") ?? false);

    final IconData categoryIcon = isDesign
        ? Icons.palette_outlined
        : isConstruction
        ? Icons.build_outlined
        : Icons.work_outline_rounded;

    final Color iconColor = isDesign
        ? const Color(0xFF6A1B9A)
        : isConstruction
        ? const Color(0xFF2E7D32)
        : const Color(0xFFE65100);

    final Color iconBg = isDesign
        ? const Color(0xFFF3E5F5)
        : isConstruction
        ? const Color(0xFFEFFDF4)
        : const Color(0xFFFFF3E0);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Header Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category Icon
                    Container(
                      width: 44,
                      height: 48,
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(categoryIcon, color: iconColor, size: 22),
                    ),
                    const SizedBox(width: 12),
                    // Title and status chips
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              if (tag1.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tag1Bg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    tag1,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: tag1Color,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                              if (tag2.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tag2Bg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    tag2,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: tag2Color,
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
                const SizedBox(height: 8),
                // 3-Column Middle Section (Budget | Category | Bids)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      // Budget Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Budget",
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF94A3B8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              budget ?? "N/A",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _verticalDivider(),
                      const SizedBox(width: 12),
                      // Category Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Category",
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF94A3B8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              category ?? "General",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                // Calendar Posted Time Row
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        posted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Send Bid / Already Bid Button
                GestureDetector(
                  onTap: onSendProposal,
                  child: Container(
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFF2E7D32)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.send,
                          color: Color(0xFF2E7D32),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          hasSubmittedProposal ? "Already Bid" : "Place Bid",
                          style: const TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 24, color: Colors.grey.shade200);
  }
}
