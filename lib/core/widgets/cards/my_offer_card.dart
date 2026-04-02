import 'package:flutter/material.dart';
import 'rounded_card.dart';

class MyOfferCard extends StatelessWidget {
  final String title;
  final String contractAmount;
  final String date;
  final String status;
  final Color statusBg;
  final Color statusColor;

  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  final bool isFreelancer;

  const MyOfferCard({
    super.key,
    required this.title,
    required this.contractAmount,
    required this.date,
    required this.status,
    required this.statusBg,
    required this.statusColor,
    this.onAccept,
    this.onReject,
    required this.isFreelancer,
  });

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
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
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    if (isFreelancer && status == "Pending")
                      PopupMenuButton<String>(
                        color: Colors.white,
                        icon: const Icon(Icons.more_vert, size: 20),
                        onSelected: (value) {
                          if (value == "accept") {
                            onAccept?.call();
                          }
                          if (value == "reject") {
                            onReject?.call();
                          }
                        },
                        itemBuilder: (context) => [
                          if (status == "Pending") ...[
                            const PopupMenuItem(
                              value: "accept",
                              child: Row(
                                children: [
                                  Icon(Icons.check, color: Colors.green, size: 18),
                                  SizedBox(width: 8),
                                  Text("Accept"),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: "reject",
                              child: Row(
                                children: [
                                  Icon(Icons.close, color: Colors.red, size: 18),
                                  SizedBox(width: 8),
                                  Text("Reject"),
                                ],
                              ),
                            ),
                          ]
                        ],
                      ),
                  ],
                ),


                /// AMOUNT
                Row(
                  children: [
                    const Icon(
                      Icons.payments_outlined,
                      size: 18,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      contractAmount,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          /// STATUS CHIP (TOP RIGHT CORNER)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}