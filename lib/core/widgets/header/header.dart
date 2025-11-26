import 'package:flutter/material.dart';
import '../../constants/colors.dart';

class AppHeader extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback onLanguageTap;
  final VoidCallback? onNotificationTap;

  const AppHeader({
    super.key,
    this.onMenuTap,
    required this.onLanguageTap,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          // MENU ICON
          GestureDetector(
            onTap: onMenuTap,
            child: const Icon(Icons.menu, size: 30, color: AppColors.primary),
          ),

          // FLAG + NOTIFICATION
          Row(
            children: [
              // -------- LANGUAGE SELECT FLAG --------
            GestureDetector(
            onTap: onLanguageTap,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2), // ← Border radius added
              child: Image.asset(
                "assets/images/flag.png",
                width: 32,
                height: 24,
                fit: BoxFit.cover,
              ),
            ),
          ),

        const SizedBox(width: 20),

              GestureDetector(
                onTap: onNotificationTap,
                child: const Icon(
                  Icons.notifications,
                  size: 28,
                  color: AppColors.primary,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
