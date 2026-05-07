import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../localization/t.dart';
import 'package:upwrkz/features/chatboat/presentation/pages/chat_list_screen.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/employer_dashboard.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/freelancer_dashboard.dart';
import 'package:upwrkz/features/freelancer_list/presentation/pages/freelancer_list.dart';
import 'package:upwrkz/features/job_list/presentation/pages/job_list.dart';
import 'package:upwrkz/features/job_post/presentation/pages/job_post_step_one.dart';
import 'package:upwrkz/features/project_screens_freelancer/presentation/pages/my_proposals.dart';
import '../../routes/smooth_route.dart';
import '../bottom_sheets/show_profile_sheet.dart';
import 'bottom_navigation bar.dart';
export 'bottom_navigation bar.dart';

Future<List<BottomNavItem>> buildNavItems() async {
  final prefs = await SharedPreferences.getInstance();

  final memberType = prefs.getString('member_type');

  // 🔥 FIX: Get profile image from correct location
  String? profileImage;
  String? userName;

  final memberDataString = prefs.getString('member_data');
  if (memberDataString != null && memberDataString.isNotEmpty) {
    final memberData = jsonDecode(memberDataString);
    if (memberData["status"] == 1 && memberData["response"] != null) {
      final responseData = memberData["response"];

      // Handle both nested and flat structures
      if (responseData.containsKey("data")) {
        // Employer structure
        profileImage = responseData["data"]["logo"];
        userName = responseData["data"]["profile_name"];
      } else {
        // Freelancer structure
        profileImage = responseData["logo"];
        userName = responseData["member_name"];
      }
    }
  }

  // Fallback to direct prefs if needed
  profileImage ??= prefs.getString('logo');
  userName ??= prefs.getString('profile_name');

  String profileLabel = "Profile";

  if (userName != null && userName.trim().isNotEmpty) {
    profileLabel = userName.trim().split(" ").first;
  }

  /// Safe image handling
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
          onTap: (context) async {
            final screen = const ChatListScreen();

            await Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 250),
                reverseTransitionDuration: const Duration(milliseconds: 120), // 👈 faster back
                pageBuilder: (_, __, ___) => const ChatListScreen(),
                transitionsBuilder: (_, animation, secondaryAnimation, child) {

                  // 👉 Detect if it's reverse (back navigation)
                  final isReverse = animation.status == AnimationStatus.reverse;

                  if (isReverse) {
                    // 🔥 BACK: no slide, just fade out quickly
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  }

                  // 👉 FORWARD: smooth slide + fade
                  const begin = Offset(1.0, 0.0);
                  const end = Offset.zero;

                  final slideTween = Tween(begin: begin, end: end)
                      .chain(CurveTween(curve: Curves.easeOut));

                  return SlideTransition(
                    position: animation.drive(slideTween),
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  );
                },
              ),
            );
          }
      ),

      BottomNavItem(
        label: t('proposals', fallback: "Proposals"),
        icon: Icons.code,
          onTap: (context) async {
            await Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 250),
                reverseTransitionDuration: const Duration(milliseconds: 120),
                pageBuilder: (_, __, ___) => const MyProposals(),
                transitionsBuilder: (_, animation, secondaryAnimation, child) {
                  final isReverse = animation.status == AnimationStatus.reverse;

                  if (isReverse) {
                    // 🔥 Smooth back (no flash)
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  }

                  // 👉 Forward (same as chat)
                  const begin = Offset(1.0, 0.0);
                  const end = Offset.zero;

                  final slideTween = Tween(begin: begin, end: end)
                      .chain(CurveTween(curve: Curves.easeOut));

                  return SlideTransition(
                    position: animation.drive(slideTween),
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  );
                },
              ),
            );
          }
      ),
      BottomNavItem(
        label: t('jobs', fallback: "Jobs"),
        icon: Icons.work_outline,
        onTap: (context) {
          Navigator.push(
            context,
            smoothRoute(const JobList(),),
          );
        },
      ),
      BottomNavItem(
        label: profileLabel,
        imageProvider: profileProvider,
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
          onTap: (context) async {
            final screen = const ChatListScreen();

            await Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 250),
                reverseTransitionDuration: const Duration(milliseconds: 120), // 👈 faster back
                pageBuilder: (_, __, ___) => const ChatListScreen(),
                transitionsBuilder: (_, animation, secondaryAnimation, child) {

                  // 👉 Detect if it's reverse (back navigation)
                  final isReverse = animation.status == AnimationStatus.reverse;

                  if (isReverse) {
                    // 🔥 BACK: no slide, just fade out quickly
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  }

                  // 👉 FORWARD: smooth slide + fade
                  const begin = Offset(1.0, 0.0);
                  const end = Offset.zero;

                  final slideTween = Tween(begin: begin, end: end)
                      .chain(CurveTween(curve: Curves.easeOut));

                  return SlideTransition(
                    position: animation.drive(slideTween),
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  );
                },
              ),
            );
          }
      ),

      BottomNavItem(
        label: t('add_post', fallback: "Add Post"),
        icon: Icons.add,
        onTap: (context) async {
          await Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 250),
              reverseTransitionDuration: const Duration(milliseconds: 120),
              pageBuilder: (_, __, ___) => const JobPostStepOne(),
              transitionsBuilder: (_, animation, secondaryAnimation, child) {
                final isReverse = animation.status == AnimationStatus.reverse;

                if (isReverse) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                }

                const begin = Offset(1.0, 0.0);
                const end = Offset.zero;

                final slideTween = Tween(begin: begin, end: end)
                    .chain(CurveTween(curve: Curves.easeOut));

                return SlideTransition(
                  position: animation.drive(slideTween),
                  child: FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                );
              },
            ),
          );
        },
      ),
      BottomNavItem(
        label: t('freelancers', fallback: "Freelancers"),
        icon: Icons.people_outline,
        onTap: (context) {
          Navigator.push(
            context,
            smoothRoute(const FreelancerList()),
          );
        },
      ),
      BottomNavItem(
        label: profileLabel,
        imageProvider: profileProvider,
        onTap: (context) => showProfileSheet(context),
      ),
    ];
  }
}
