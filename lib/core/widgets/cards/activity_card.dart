import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import 'rounded_card.dart';

class ActivityCard extends StatelessWidget {
  final String title;
  final String profile;
  final String message;
  final String date;
  final String timeAgo;

  const ActivityCard({
    super.key,
    required this.title,
    required this.profile,
    required this.message,
    required this.date,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: Image.asset(profile, width: 40, height: 40, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const Icon(Icons.keyboard_arrow_right, color: AppColors.primary,),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('$message,  ', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                    const SizedBox(height: 4),
                    Text(date, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(timeAgo, style: const TextStyle(fontSize: 12, color: Colors.black45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
