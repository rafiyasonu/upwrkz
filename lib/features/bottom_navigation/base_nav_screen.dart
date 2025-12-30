import 'package:flutter/material.dart';

import '../../core/session/session.dart';
import '../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../core/widgets/bottom_navigation/nav_item.dart';

class BaseNavScreen extends StatelessWidget {
  final Widget body;
  final int selectedIndex;

  const BaseNavScreen({
    super.key,
    required this.body,
    required this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: userSession.isFreelancer,
      builder: (context, isFreelancer, _) {
        final navItems = buildNavItems(); // 👈 uses userSession

        return Scaffold(
          body: body,
          bottomNavigationBar: AppBottomNavigationBar(
            selectedIndex: selectedIndex,
            items: navItems,
            onItemSelected: (index) {
              _navigate(context, index);
            },
          ),
        );
      },
    );
  }

  void _navigate(BuildContext context, int index) {
    final items = buildNavItems();
    final item = items[index];

    if (item.screen == null) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BaseNavScreen(
          body: item.screen!,
          selectedIndex: index,
        ),
      ),
    );
  }
}