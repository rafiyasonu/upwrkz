import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/features/chatboat/presentation/pages/chat_list_screen.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/employer_dashboard.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/freelancer_dashboard.dart';
import 'package:upwrkz/features/freelancer_list/presentation/pages/freelancer_list.dart';
import 'package:upwrkz/features/job_list/presentation/pages/job_list.dart';
import 'package:upwrkz/features/job_post/presentation/pages/job_post_step_one.dart';
import 'package:upwrkz/features/profile/presentation/pages/profile.dart';
import 'package:upwrkz/features/project_screens_freelancer/presentation/pages/my_proposals.dart';
import '../bottom_sheets/show_profile_sheet.dart';
import 'bottom_navigation bar.dart';

Future<List<BottomNavItem>> buildNavItems() async {
  final prefs = await SharedPreferences.getInstance();

  final memberType = prefs.getString('member_type');

  /// 👇 read cached profile image
  final profileImage = prefs.getString('profile_image');

  /// 👇 decide image source
  final ImageProvider profileProvider =
  (profileImage != null && profileImage.isNotEmpty)
      ? NetworkImage(profileImage)
      : const AssetImage("assets/images/profileimg.png");

  void showProfileSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const ShowProfileSheet(),
    );
  }

  if (memberType == 'F') {
    return [
      BottomNavItem(
        label: "Dashboard",
        icon: Icons.grid_view,
        screen: FreelancerDashboard(),
      ),
      BottomNavItem(
        label: "Chats",
        icon: Icons.chat_bubble_outline,
        onTap: (context) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ChatListScreen(),
            ),
          );
        },
      ),

      BottomNavItem(
        label: "Proposals",
        icon: Icons.code,
        onTap: (context) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MyProposals()),
          );
        },
      ),
      BottomNavItem(
        label: "Jobs",
        icon: Icons.work_outline,
        screen: JobList(),
      ),
      BottomNavItem(
        label: "Profile",
        imageProvider: profileProvider, // ✅ dynamic
        onTap: (context) => showProfileSheet(context),
      ),
    ];
  } else {
    return [
      BottomNavItem(
        label: "Dashboard",
        icon: Icons.grid_view,
        screen: EmployerDashboard(),
      ),
      BottomNavItem(
        label: "Chats",
        icon: Icons.chat_bubble_outline,
        onTap: (context) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ChatListScreen(),
            ),
          );
        },
      ),

      BottomNavItem(
        label: "Add Post",
        icon: Icons.add,
        onTap: (context) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => JobPostStepOne()),
          );
        },
      ),
      BottomNavItem(
        label: "Freelancers",
        icon: Icons.people_outline,
        screen: FreelancerList(),
      ),
      BottomNavItem(
        label: "Profile",
        imageProvider: profileProvider, // ✅ dynamic
        onTap: (context) => showProfileSheet(context),
      ),
    ];
  }
}
