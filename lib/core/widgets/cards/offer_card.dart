import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import 'rounded_card.dart';
import 'status_chip.dart';

class OfferCard extends StatelessWidget {
  final String title;
  final String budget;
  final String date;
  final String status;
  final Color statusBg;
  final Color statusColor;

  const OfferCard({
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              const Icon(Icons.keyboard_arrow_right, color: AppColors.primary,),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            "Budget: $budget, Date: $date",
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 10),
          StatusChip(label: status, bgColor: statusBg, textColor: statusColor),
        ],
      ),
    );
  }
}
