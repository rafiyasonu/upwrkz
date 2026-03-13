import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import 'rounded_card.dart';
import 'status_chip.dart';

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
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: RoundedCard(
        child: Stack(
          children: [

            /// MAIN CONTENT
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// POSTED + FIXED CHIP
                Row(
                  children: [
                    Text(
                      posted,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(width: 8),

                    StatusChip(
                      label: tag1,
                      bgColor: tag1Bg,
                      textColor: tag1Color,
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                /// TITLE + MENU
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 20),
                      onSelected: (value) {
                        if (value == "proposal") {
                          onSendProposal?.call();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: "proposal",
                          child: Text(
                            hasSubmittedProposal
                                ? "Revised Proposal"
                                : "Send Proposal",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            /// SECOND STATUS CHIP (TOP RIGHT CORNER)
            Positioned(
              top: 0,
              right: 0,
              child: StatusChip(
                label: tag2,
                bgColor: tag2Bg,
                textColor: tag2Color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}