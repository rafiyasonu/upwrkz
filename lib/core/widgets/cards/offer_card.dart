import 'package:flutter/material.dart';
import 'rounded_card.dart';

class OfferCard extends StatelessWidget {
  final String title;
  final String contractAmount;
  final String date;
  final String status;
  final Color statusBg;
  final Color statusColor;

  final VoidCallback? onAccept;   // NEW
  final VoidCallback? onReject;   // NEW

  const OfferCard({
    super.key,
    required this.title,
    required this.contractAmount,
    required this.date,
    required this.status,
    required this.statusBg,
    required this.statusColor,
    this.onAccept,   // NEW
    this.onReject,   // NEW
  });

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Title + Arrow
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            /// Status Chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(8),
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

            const SizedBox(height: 8),

            /// Contract Amount
            Text(
              contractAmount,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 4),

            /// Time • Date
            Text(
              date,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 16),

            /// Bottom Buttons
            Row(
              children: [

                if (status == "Pending") ...[
                  /// Cancel Button
                  GestureDetector(
                    onTap: onReject,  // 🔥 Trigger callback
                    child: Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.red,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  /// Accept Button
                  Expanded(
                    child: GestureDetector(
                      onTap: onAccept,  // 🔥 Trigger callback
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.green),
                        ),
                        alignment: Alignment.center,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check, color: Colors.green, size: 18),
                            SizedBox(width: 6),
                            Text(
                              "Accept",
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ]

              ],
            ),
          ],
        ),
      ),
    );
  }
}