import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class NextButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color color;
  final EdgeInsets padding;
  final double borderRadius;

  const NextButton({
    super.key,
    required this.text,
    required this.onTap,
    this.color = AppColors.primary,
    this.padding = const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
    this.borderRadius = 40,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Row(
          children: [
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
