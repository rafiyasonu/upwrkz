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

  void _handleTap(
      BuildContext context,
      int index,
      ) {
    final item = items[index];

    // 🔥 ACTION ITEM (NO TAB CHANGE)
    if (item.onTap != null) {
      item.onTap!(context);
      return;
    }

    // 🔥 NORMAL TAB
    if (item.screen != null) {
      onItemSelected(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        /// 🔹 MAIN BAR
        Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 10),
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
              if (index == 2) return const SizedBox(width: 80);

              final item = items[index];
              final isSelected = selectedIndex == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () => _handleTap(context, index),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        item.imagePath != null
                            ? CircleAvatar(
                          radius: 10,
                          backgroundImage:
                          AssetImage(item.imagePath!),
                        )
                            : Icon(
                          item.icon,
                          size: 20,
                          color: isSelected
                              ? AppColors.primary
                              : Colors.grey,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        /// 🔵 CENTER FLOATING BUTTON
        Positioned(
          top: -24,
          left: MediaQuery.of(context).size.width / 2 - 32,
          child: GestureDetector(
            onTap: () => _handleTap(context, 2),
            child: Column(
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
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
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  items[2].label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: selectedIndex == 2
                        ? AppColors.primary
                        : Colors.black54,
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
