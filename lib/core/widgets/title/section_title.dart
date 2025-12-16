import 'package:flutter/material.dart';

import '../../constants/colors.dart';

class SectionTitle extends StatelessWidget {
  final String normalText;
  final String boldText;
  final Color boldColor;
  final double fontSize;

  const SectionTitle({
    Key? key,
    required this.normalText,
    required this.boldText,
    this.boldColor = AppColors.primary,
    this.fontSize = 22,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: normalText,
        style: TextStyle(
          fontSize: fontSize,
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
        children: [
          TextSpan(
            text: boldText,
            style: TextStyle(
              color: boldColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
