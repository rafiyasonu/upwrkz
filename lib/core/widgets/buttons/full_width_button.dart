import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class FullWidthButton extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;
  final bool isLoading;

  const FullWidthButton({
    super.key,
    required this.title,
    required this.onTap,
    this.color = const Color(0xFF64BE43),
    this.textColor = Colors.white,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(30),
        ),
        alignment: Alignment.center,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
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
