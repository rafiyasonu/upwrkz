import 'package:flutter/material.dart';
import '../../../features/freelancer_dashboard/freelancer_dashboard.dart';
import '../../../features/profile/profile.dart';
import '../bottom_sheets/show_profile_sheet.dart';
import 'bottom_navigation bar.dart';

List<BottomNavItem> buildNavItems() {
  return [
    BottomNavItem(label: "Home", icon: Icons.home_outlined, screen: Profile()),
    BottomNavItem(label: "Chats", icon: Icons.chat_bubble_outline, screen: Profile()),
    BottomNavItem(label: "Dashboard", icon: Icons.grid_view, screen: FreelancerDashboard()),
    BottomNavItem(label: "Jobs", icon: Icons.work_outline, screen: Profile()),
    BottomNavItem(
      label: "Profile",
      imagePath: "assets/images/profileimg.png",
      onTap: (context) {
        showProfileSheet(context);   // ✅ Correct function
      },
    ),
  ];
}
