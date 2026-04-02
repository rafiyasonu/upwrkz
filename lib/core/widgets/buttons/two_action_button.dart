import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class TwoActionButtons extends StatelessWidget {
  final String leftText;
  final String rightText;
  final VoidCallback onLeftTap;
  final VoidCallback onRightTap;

  const TwoActionButtons({
    super.key,
    required this.leftText,
    required this.rightText,
    required this.onLeftTap,
    required this.onRightTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left button
        Expanded(
          child: GestureDetector(
            onTap: onLeftTap,
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 1.6),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                leftText,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 16),

        // Right button
        Expanded(
          child: GestureDetector(
            onTap: onRightTap,
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(2, 4),
                    blurRadius: 6,
                    color: Colors.black.withOpacity(0.15),
                  ),
                ],
              ),
              child: Text(
                rightText,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
