import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -2),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isSelected = selectedIndex == index;

          return GestureDetector(
            onTap: () {
              onItemSelected(index);

              // Case 1: item has custom onTap (example: Profile bottom sheet)
              if (item.onTap != null) {
                item.onTap!(context);
                return;
              }

              // Case 2: navigate to screen (screen is required here)
              if (item.screen != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => item.screen!),
                );
              }
            },

            child: SizedBox(
              width: 70,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (index == 2)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Icon(
                        item.icon,
                        size: 26,
                        color: isSelected ? Colors.green : Colors.grey,
                      ),
                    )
                  else if (item.imagePath != null)
                    CircleAvatar(
                      radius: isSelected ? 16 : 14,
                      backgroundImage: AssetImage(item.imagePath!),
                    )
                  else
                    Icon(
                      item.icon,
                      size: 26,
                      color: isSelected ? Colors.green : Colors.grey,
                    ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? Colors.green : Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
