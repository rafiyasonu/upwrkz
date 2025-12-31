import 'package:flutter/material.dart';

import '../../core/session/session.dart';
import '../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../core/widgets/bottom_navigation/nav_item.dart';

class BaseNavScreen extends StatefulWidget {
  final int initialIndex;

  const BaseNavScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<BaseNavScreen> createState() => _BaseNavScreenState();
}

class _BaseNavScreenState extends State<BaseNavScreen> {
  late int _selectedIndex;
  late List<BottomNavItem> _navItems;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _navItems = buildNavItems();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: userSession.isFreelancer,
      builder: (context, _, __) {
        _navItems = buildNavItems(); // refresh when role changes

        return Scaffold(
          body: _navItems[_selectedIndex].screen,

          bottomNavigationBar: AppBottomNavigationBar(
            selectedIndex: _selectedIndex,
            items: _navItems,
            onItemSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
          ),
        );
      },
    );
  }
}
