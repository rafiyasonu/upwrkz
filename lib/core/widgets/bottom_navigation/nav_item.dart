import 'package:flutter/material.dart';

import '../../../features/profile/profile.dart';
import 'bottom_navigation bar.dart';

List<BottomNavItem> buildNavItems() {
  return [
    BottomNavItem(label: "Home", icon: Icons.home_outlined, screen: Profile()),
    BottomNavItem(label: "Chats", icon: Icons.chat_bubble_outline, screen: Profile()),
    BottomNavItem(label: "Dashboard", icon: Icons.grid_view, screen: Profile()),
    BottomNavItem(label: "Jobs", icon: Icons.work_outline, screen: Profile()),
    BottomNavItem(label: "Profile", imagePath: "assets/profile.jpg", screen: Profile()),
  ];
}
