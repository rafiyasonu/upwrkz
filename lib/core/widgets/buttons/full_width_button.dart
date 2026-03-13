import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class FullWidthButton extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;

  const FullWidthButton({
    super.key,
    required this.title,
    required this.onTap,
    this.color = const Color(0xFF64BE43),
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(30),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
