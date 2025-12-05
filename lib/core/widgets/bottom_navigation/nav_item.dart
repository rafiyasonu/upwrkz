import 'package:flutter/material.dart';
import 'package:upwrkz/features/chatboat/presentation/pages/chat_list_screen.dart';
import 'package:upwrkz/features/job_list/presentation/pages/job_list.dart';
import '../../../features/dashboard/presentation/pages/freelancer_dashboard.dart';
import '../../../features/job_post/presentation/pages/job_post_step_one.dart';
import '../../../features/profile/presentation/pages/profile.dart';
import '../../session/session.dart';
import '../bottom_sheets/show_profile_sheet.dart';
import 'bottom_navigation bar.dart';

List<BottomNavItem> buildNavItems() {
  if (userSession.isFreelancer) {
    return [
      BottomNavItem(
          label: "Home", icon: Icons.home_outlined, screen: Profile()),
      BottomNavItem(
          label: "Chats", icon: Icons.chat_bubble_outline, screen: ChatListScreen()),
      BottomNavItem(label: "Dashboard",
          icon: Icons.grid_view,
          screen: FreelancerDashboard()),

      // ✅ Updated to JobsScreen()
      BottomNavItem(label: "Jobs", icon: Icons.work_outline, screen: JobList()),

      BottomNavItem(
        label: "Profile",
        imagePath: "assets/images/profileimg.png",
        onTap: (context) {
          showProfileSheet(context);
        },
      ),
    ];
  } else {
    return [
      BottomNavItem(
          label: "Home", icon: Icons.home_outlined, screen: Profile()),
      BottomNavItem(
          label: "Chats", icon: Icons.chat_bubble_outline, screen: ChatListScreen()),
      BottomNavItem(label: "Dashboard",
          icon: Icons.grid_view,
          screen: FreelancerDashboard()),

      // ✅ Updated to JobsScreen()
      BottomNavItem(label: "Post Job", icon: Icons.add_box_outlined, screen: JobPostStepOne()),

      BottomNavItem(
        label: "Profile",
        imagePath: "assets/images/profileimg.png",
        onTap: (context) {
          showProfileSheet(context);
        },
      ),
    ];
  }
}


