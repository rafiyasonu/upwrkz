import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

class BackContinueButton extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onContinue;

  const BackContinueButton({
    super.key,
    required this.onBack,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // BACK BUTTON
        Expanded(
          child: GestureDetector(
            onTap: onBack,
            child: Container(
              height: 55,
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              alignment: Alignment.center,
              child: const Text(
                "Back",
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),

        // CONTINUE BUTTON
        Expanded(
          child: GestureDetector(
            onTap: onContinue,
            child: Container(
              height: 55,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(0),
              ),
              alignment: Alignment.center,
              child: const Text(
                "Next",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
