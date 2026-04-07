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
  final bool isHired;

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
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: RoundedCard(
        child: Stack(
          children: [

            /// MAIN CONTENT
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(15, 15, 0, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              
                  /// Posted + Job Type
                  Row(
                    children: [
                      Text(
                        posted,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
              
                      const SizedBox(width: 10),
              
                      StatusChip(
                        label: tag1,
                        bgColor: tag1Bg,
                        textColor: tag1Color,
                      ),
                    ],
                  ),
              
                  /// Title Row + Menu
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              
                      /// Title
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              
                      /// Triple Dot Menu
                      // if (!isHired)
                      //   PopupMenuButton<int>(
                      //     icon: const Icon(Icons.more_vert, size: 20),
                      //     padding: EdgeInsets.zero,
                      //     color: Colors.white,
                      //     onSelected: (value) {
                      //       if (value == 1) {
                      //         onSendProposal?.call();
                      //       }
                      //     },
                      //     itemBuilder: (context) => [
                      //       PopupMenuItem(
                      //         value: 1,
                      //         child: Row(
                      //           children: [
                      //             const Icon(Icons.send, size: 18),
                      //             const SizedBox(width: 8),
                      //             Text(
                      //               hasSubmittedProposal
                      //                   ? "Revised Proposal"
                      //                   : "Send Proposal",
                      //             ),
                      //           ],
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                    ],
                  ),
                ],
              ),
            ),

            /// STATUS CHIP (Top Right)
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