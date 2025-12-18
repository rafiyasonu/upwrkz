import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

class BottomNavItem {
  final String label;
  final IconData? icon;
  final String? imagePath;
  final Widget? screen;
  final Function(BuildContext context)? onTap;

  BottomNavItem({
    required this.label,
    this.icon,
    this.imagePath,
    this.screen,
    this.onTap,
  });
}

class AppBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final List<BottomNavItem> items;

  const AppBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.items,
  });

  @ override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        /// 🔹 Main Bar
        Container(
          height: 78,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(items.length, (index) {
              if (index == 2) {
                /// Empty space for center button
                return const SizedBox(width: 90);
              }

              final item = items[index];
              final isSelected = selectedIndex == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    onItemSelected(index);

                    if (item.onTap != null) {
                      item.onTap!(context);
                      return;
                    }

                    if (item.screen != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => item.screen!),
                      );
                    }
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      item.imagePath != null
                          ? CircleAvatar(
                        radius: 15,
                        backgroundImage:
                        AssetImage(item.imagePath!),
                      )
                          : Icon(
                        item.icon,
                        size: 24,
                        color: isSelected
                            ? AppColors.primary
                            : Colors.grey,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected
                              ? AppColors.primary
                              : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),

        /// 🔹 Floating Center Button
        /// 🔹 Floating Center Button + Label
        Positioned(
          top: -28,
          left: MediaQuery.of(context).size.width / 2 - 32,
          child: GestureDetector(
            onTap: () {
              onItemSelected(2);
              final item = items[2];
              if (item.screen != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => item.screen!),
                );
              }
            },
            child: Column(
              children: [
                Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Icon(
                    items[2].icon,
                    size: 26,
                    color: selectedIndex == 2
                        ? AppColors.primary
                        : Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  items[2].label, // ✅ Dashboard
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: selectedIndex == 2
                        ? AppColors.primary
                        : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
