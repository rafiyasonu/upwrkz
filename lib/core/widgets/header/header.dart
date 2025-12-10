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

      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(12, 35, 12, 8),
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
                  width: 28,
                  height: 20,
                  fit: BoxFit.cover,
                ),
              ),
            ),

          const SizedBox(width: 10),

                GestureDetector(
                  onTap: onNotificationTap,
                  child: const Icon(
                    Icons.notifications,
                    size: 26,
                    color: AppColors.primary,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
