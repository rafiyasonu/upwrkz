import 'package:flutter/material.dart';

import '../../core/localization/t.dart';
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

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: userSession.isFreelancer,
      builder: (context, isFreelancer, _) {
        return FutureBuilder<List<BottomNavItem>>(
          future: buildNavItems(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Text(t('Error: ${snapshot.error}')),
                ),
              );
            }

            final navItems = snapshot.data!;

            return Scaffold(
              body: navItems[_selectedIndex].screen,
              bottomNavigationBar: AppBottomNavigationBar(
                selectedIndex: _selectedIndex,
                items: navItems,
                onItemSelected: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
              ),
            );
          },
        );
      },
    );
  }
}