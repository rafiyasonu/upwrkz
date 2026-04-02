import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import 'rounded_card.dart';
import 'status_chip.dart';

class InvoiceListCard extends StatelessWidget {
  final String title;
  final String budget;
  final String date;
  final String status;
  final Color statusBg;
  final Color statusColor;

  const InvoiceListCard({
    super.key,
    required this.title,
    required this.budget,
    required this.date,
    required this.status,
    required this.statusBg,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_right, color: AppColors.primary),
                /// Triple dot when PENDING
                // status.toLowerCase() == "pending"
                //     ? GestureDetector(
                //   onTapDown: (TapDownDetails details) {
                //     _showInvoiceMenu(context, details.globalPosition);
                //   },
                //   child: const Icon(Icons.more_vert, color: AppColors.primary),
                // )
                //     : const Icon(Icons.keyboard_arrow_right, color: AppColors.primary),
              ],
            ),

            const SizedBox(height: 4),

            Text(
              "Budget: $budget, Date: $date",
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 10),

            StatusChip(
              label: status,
              bgColor: statusBg,
              textColor: statusColor,
            ),
          ],
        ),
      ),
    );
  }

  /// ----------------- POPUP MENU -----------------
  void _showInvoiceMenu(BuildContext context, Offset position) async {
    final selected = await showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(2),
      ),
      color: Colors.white,
      items: [
        PopupMenuItem(
          value: "view",
          child: Text(
            "View Invoice",
            style: TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        PopupMenuItem(
          value: "accept",
          child: Text(
            "Accept Invoice",
            style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        PopupMenuItem(
          value: "reject",
          child: Text(
            "Reject Invoice",
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    if (selected == null) return;

    if (selected == "view") {
      print("View Invoice");
    } else if (selected == "accept") {
      print("Accept Invoice");
    } else if (selected == "reject") {
      print("Reject Invoice");
    }
  }
}
