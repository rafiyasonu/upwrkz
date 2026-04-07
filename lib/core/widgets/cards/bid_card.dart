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
  final bool hasSubmittedProposal;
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
    this.onTap,
    this.onSendProposal,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: RoundedCard(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// Title
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              /// Status Chips Row (below title - LEFT aligned)
              Row(
                children: [
                  StatusChip(
                    label: tag2, // Pending
                    bgColor: tag2Bg,
                    textColor: tag2Color,
                  ),
                  const SizedBox(width: 8),
                  StatusChip(
                    label: tag1, // Fixed / Hourly
                    bgColor: tag1Bg,
                    textColor: tag1Color,
                  ),
                ],
              ),

              const SizedBox(height: 10),

              /// Time + Posted Row (Single Line)
              Text(
                "$posted",
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 12),

              /// Send Proposal Button (Exact Match Style)
              GestureDetector(
                onTap: onSendProposal,// 🔥 Trigger callback
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.green),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.send, color: Colors.green, size: 18),
                      const SizedBox(width: 6),
                      // Text(
                      //   hasSubmittedProposal
                      //       ? "Revised Proposal"
                      //       : "Send Proposal",
                      //   style: const TextStyle(
                      //     color: Colors.green,
                      //     fontWeight: FontWeight.w600,
                      //   ),
                      // ),

                      Text(
                        hasSubmittedProposal
                            ? "Already Bid"
                            : "Send Bid",
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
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
    );
  }
}