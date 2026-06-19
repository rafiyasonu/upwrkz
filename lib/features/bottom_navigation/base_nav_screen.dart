import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../core/localization/t.dart';
import '../../core/session/session.dart';
import '../../core/widgets/bottom_navigation/nav_item.dart';
import '../../core/widgets/sidebar/sidebar.dart';
import '../../Utils/sidebar_state.dart';

class BaseNavScreen extends StatefulWidget {
  final int initialIndex;

  const BaseNavScreen({super.key, this.initialIndex = 0});

  @override
  State<BaseNavScreen> createState() => _BaseNavScreenState();
}

class _BaseNavScreenState extends State<BaseNavScreen> {
  late int _selectedIndex;
  Future<List<BottomNavItem>>? _navItemsFuture;
  bool? _lastIsFreelancer;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _initNavItems();
    userSession.isFreelancer.addListener(_initNavItems);
  }

  void _initNavItems() {
    final currentIsFreelancer = userSession.isFreelancer.value;
    if (_lastIsFreelancer == currentIsFreelancer && _navItemsFuture != null) {
      return;
    }
    _lastIsFreelancer = currentIsFreelancer;

    if (mounted) {
      setState(() {
        _navItemsFuture = buildNavItems();
      });
    }
  }

  @override
  void dispose() {
    userSession.isFreelancer.removeListener(_initNavItems);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<BottomNavItem>>(
      future: _navItemsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            snapshot.data == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text(t('Error: ${snapshot.error}'))),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        final navItems = snapshot.data!;

        return Scaffold(
          key: baseScaffoldKey,
          drawer: const Sidebar(),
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
  }
}
