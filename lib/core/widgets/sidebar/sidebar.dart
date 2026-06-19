import 'dart:convert';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/Resolution/dispute_list.dart';
import 'package:upwrkz/features/authentication/presentation/pages/login.dart';
import 'package:upwrkz/features/chatboat/presentation/pages/chat_list_screen.dart';
import 'package:upwrkz/features/finance_screens/presentation/pages/invoice.dart';
import 'package:upwrkz/features/finance_screens/presentation/pages/transaction.dart';
import 'package:upwrkz/features/finance_screens/presentation/pages/widthraw.dart';
import 'package:upwrkz/features/profile/presentation/pages/profile_employer.dart';
import 'package:upwrkz/features/project_screens_employer/presentation/pages/all_contract.dart';
import 'package:upwrkz/features/project_screens_employer/presentation/pages/all_offers.dart';
import 'package:upwrkz/features/project_screens_employer/presentation/pages/all_posting.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/favorite_freelancer.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';

import '../../../Utils/auth_user.dart';
import '../../../Utils/sidebar_state.dart';
import '../../../core/session/session.dart';

import '../../../features/bottom_navigation/base_nav_screen.dart';
import '../../../features/finance_screens/presentation/pages/add_fund.dart';
import '../../../features/job_post/presentation/pages/job_post_step_one.dart';
import '../../../features/profile/presentation/pages/edit_profile.dart';
import '../../../features/project_screens_freelancer/presentation/pages/my_contracts.dart';
import '../../../features/project_screens_freelancer/presentation/pages/my_offers.dart';
import '../../../features/project_screens_freelancer/presentation/pages/my_proposals.dart';
import '../../../features/sidebar_menu_screens/presentation/pages/favorite_jobs.dart';
import '../../../features/sidebar_menu_screens/presentation/pages/reviews.dart';
import '../../../features/sidebar_menu_screens/presentation/pages/settings.dart';
import '../../localization/t.dart';
import '../../routes/smooth_route.dart';

class Sidebar extends StatefulWidget {
  const Sidebar({super.key});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  final AuthUser _authUser = AuthUser();

  String expandedMenu = "";
  String? memberType;
  String? memberData;

  SidebarProfileModel? profile;
  bool isProfileLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeMemberType();
    _loadProfileFromStorage();
  }

  Future<void> _loadProfileFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberDataString = prefs.getString('member_data');

      if (memberDataString != null && memberDataString.isNotEmpty) {
        final memberData = jsonDecode(memberDataString);

        if (memberData["status"] == 1 && memberData["response"] != null) {
          final userData = memberData["response"]; // ✅ FIXED

          print('Loaded user data from storage: $userData');

          setState(() {
            final data = userData['data'] ?? {};

            final String storedName = prefs.getString('member_name') ?? '';

            profile = SidebarProfileModel(
              name: (data['member_type'] == 'C')
                  ? (storedName.isNotEmpty
                        ? storedName
                        : 'No Name') // ✅ FORCE from prefs
                  : (userData['member_name'] ?? 'No Name'),

              designation: (userData['data']?['member_type'] == 'C')
                  ? (userData['data']['profile_name'] ?? 'Client')
                  : (userData['member_heading'] ?? 'Freelancer'),

              image: userData['logo'] ?? data['logo'] ?? '',
            );

            isProfileLoading = false;
          });
        } else {
          isProfileLoading = false;
        }
      } else {
        isProfileLoading = false;
      }
    } catch (e) {
      print('Error loading profile from storage: $e');
      setState(() {
        isProfileLoading = false;
      });
    }
  }

  Future<void> _initializeMemberType() async {
    final prefs = await SharedPreferences.getInstance();

    // Get member type
    final storedMemberType = prefs.getString('member_type');
    print('Member Type from pref: $storedMemberType');

    // Get member data
    final memberDataString = prefs.getString('member_data');

    if (memberDataString != null) {
      try {
        final memberData = jsonDecode(memberDataString);
        print('Full Member Data from storage: $memberData');

        // Extract member_type from your structure
        String? extractedMemberType;

        if (memberData["status"] == 1 &&
            memberData["response"] != null &&
            memberData["response"]["data"] != null) {
          extractedMemberType = memberData["response"]["member_type"];
          print('Extracted member_type from data: $extractedMemberType');
        }

        setState(() {
          // Use the extracted member_type first, fallback to stored member_type
          memberType = extractedMemberType ?? storedMemberType;
          this.memberData = memberDataString;
        });
      } catch (e) {
        print('Error decoding JSON: $e');
      }
    } else {
      print('member_data is null or empty in SharedPreferences');
    }
  }

  void toggleMenu(String menu) {
    setState(() {
      expandedMenu = expandedMenu == menu ? "" : menu;
    });
  }

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    // 1️⃣ Logout from OneSignal
    try {
      OneSignal.logout();
      debugPrint("🔔 OneSignal logout called");
    } catch (e) {
      debugPrint("❌ OneSignal logout error: $e");
    }

    await prefs.remove('member_data');
    await prefs.remove('member_type');
    userSession.isFreelancer.value = false;
    activeSidebarItem.value = "";
    Navigator.of(context).pop();
    Navigator.of(
      context,
    ).pushAndRemoveUntil(smoothRoute(const Login()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: activeSidebarItem,
      builder: (context, activeMenu, _) {
        return Drawer(
          width: MediaQuery.of(context).size.width,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// HEADER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset("assets/images/logo.png", height: 38),
                      IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.close,
                          size: 22,
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  /// PROFILE
                  _buildProfileSection(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          /// DASHBOARD
                          SidebarItem(
                            icon: Icons.dashboard_outlined,
                            label: t('dashboard', fallback: 'Dashboard'),
                            isActive: activeMenu == "Dashboard",
                            onTap: () {
                              activeSidebarItem.value = "Dashboard";
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                smoothRoute(
                                  const BaseNavScreen(initialIndex: 0),
                                ),
                              );
                            },
                          ),
                          Divider(
                            height: 1,
                            thickness: 0.4,
                            color: Colors.grey.shade200,
                          ),

                          /// MESSAGE
                          SidebarItem(
                            icon: Icons.message_outlined,
                            label: t('chats', fallback: 'Chats'),
                            isActive: activeMenu == "Message",
                            onTap: () async {
                              activeSidebarItem.value = "Message";
                              Navigator.pop(context);
                              await Navigator.push(
                                context,
                                smoothRoute(const ChatListScreen()),
                              );
                              dashboardRefreshNotifier.value++;
                            },
                          ),
                          Divider(
                            height: 1,
                            thickness: 0.4,
                            color: Colors.grey.shade200,
                          ),

                          /// NOTIFICATIONS
                          ValueListenableBuilder<int>(
                            valueListenable: notificationCount,
                            builder: (_, count, __) {
                              return SidebarItem(
                                icon: Icons.notifications_none,
                                label: t(
                                  'notifications',
                                  fallback: 'Notifications',
                                ),
                                badgeCount: count > 0 ? count : null,
                                isActive: activeMenu == "Notifications",
                                onTap: () async {
                                  activeSidebarItem.value = "Notifications";
                                  Navigator.pop(context);
                                  await Navigator.push(
                                    context,
                                    smoothRoute(const NotificationScreen()),
                                  );
                                  dashboardRefreshNotifier.value++;
                                },
                              );
                            },
                          ),
                          Divider(
                            height: 1,
                            thickness: 0.4,
                            color: Colors.grey.shade200,
                          ),

                          /// FAVORITE
                          SidebarItem(
                            icon: Icons.favorite_border,
                            label: t('favorite', fallback: 'Favorite'),
                            isActive: activeMenu == "Favorite",
                            onTap: () async {
                              activeSidebarItem.value = "Favorite";
                              Navigator.pop(context);

                              if (memberType == 'F') {
                                // 👩‍💻 Freelancer → Favorite Jobs
                                await Navigator.push(
                                  context,
                                  smoothRoute(const FavoriteJobs()),
                                );
                              } else {
                                // 🏢 Employer → Favorite Freelancer
                                await Navigator.push(
                                  context,
                                  smoothRoute(const FavoriteFreelancer()),
                                );
                              }
                              dashboardRefreshNotifier.value++;
                            },
                          ),
                          Divider(
                            height: 1,
                            thickness: 0.4,
                            color: Colors.grey.shade200,
                          ),

                          /// FAVORITE
                          SidebarItem(
                            icon: Icons.favorite_border,
                            label: t('resolutions', fallback: 'Resolutions'),
                            isActive: activeMenu == "Resolutions",
                            onTap: () async {
                              activeSidebarItem.value = "Resolutions";
                              Navigator.pop(context);
                              await Navigator.push(
                                context,
                                smoothRoute(const DisputeList()),
                              );
                              dashboardRefreshNotifier.value++;
                            },
                          ),
                          Divider(
                            height: 1,
                            thickness: 0.4,
                            color: Colors.grey.shade200,
                          ),

                          /// REVIEWS
                          ValueListenableBuilder<int>(
                            valueListenable: reviewCount,
                            builder: (_, count, __) {
                              return SidebarItem(
                                icon: Icons.star_border,
                                label: t('reviews', fallback: 'Reviews'),
                                badgeCount: count > 0 ? count : null,
                                isActive: activeMenu == "Reviews",
                                onTap: () async {
                                  activeSidebarItem.value = "Reviews";
                                  Navigator.pop(context);
                                  await Navigator.push(
                                    context,
                                    smoothRoute(const Reviews()),
                                  );
                                  dashboardRefreshNotifier.value++;
                                },
                              );
                            },
                          ),
                          Divider(
                            height: 1,
                            thickness: 0.4,
                            color: Colors.grey.shade200,
                          ),

                          /// FINANCE
                          SidebarItem(
                            icon: Icons.bar_chart_outlined,
                            label: t('finance', fallback: 'Finance'),
                            showArrow: true,
                            isExpanded: expandedMenu == "finance",
                            isActive: activeMenu == "Finance",
                            onTap: () => toggleMenu("finance"),
                          ),

                          if (expandedMenu == "finance")
                            SubmenuList(
                              items: const [
                                "Add Fund",
                                "Transaction",
                                "Withdraw",
                                "Invoice",
                              ],
                              onItemTap: (item) async {
                                activeSidebarItem.value = item;
                                Navigator.pop(context);
                                await Navigator.push(
                                  context,
                                  smoothRoute(
                                    {
                                      "Add Fund": const AddFund(),
                                      "Transaction": const Transaction(),
                                      "Withdraw": const Withdraw(),
                                      "Invoice": const Invoice(),
                                    }[item]!,
                                  ),
                                );
                                dashboardRefreshNotifier.value++;
                              },
                            ),
                          Divider(
                            height: 1,
                            thickness: 0.4,
                            color: Colors.grey.shade200,
                          ),

                          /// PROJECTS
                          SidebarItem(
                            icon: Icons.insert_drive_file_outlined,
                            label: t('projects', fallback: 'Projects'),
                            showArrow: true,
                            isExpanded: expandedMenu == "projects",
                            isActive: activeMenu == "Projects",
                            onTap: () => toggleMenu("projects"),
                          ),

                          if (expandedMenu == "projects")
                            (memberType == 'F')
                                ? SubmenuList(
                                    // 👩‍💻 FREELANCER MENU
                                    items: const [
                                      "My Proposals",
                                      "My Offers",
                                      "My Contracts",
                                    ],
                                    onItemTap: (item) async {
                                      activeSidebarItem.value = item;
                                      Navigator.pop(context);
                                      await Navigator.push(
                                        context,
                                        smoothRoute(
                                          {
                                            "My Proposals": const MyProposals(),
                                            "My Offers": const MyOffers(),
                                            "My Contracts": const MyContracts(),
                                          }[item]!,
                                        ),
                                      );
                                      dashboardRefreshNotifier.value++;
                                    },
                                  )
                                : SubmenuList(
                                    // 🏢 EMPLOYER MENU
                                    items: const [
                                      "All Posting",
                                      "All Offers",
                                      "All Contracts",
                                      "Post a Job",
                                    ],
                                    onItemTap: (item) async {
                                      activeSidebarItem.value = item;
                                      Navigator.pop(context);
                                      await Navigator.push(
                                        context,
                                        smoothRoute(
                                          {
                                            "All Posting": const AllPosting(),
                                            "All Offers": const AllOffers(),
                                            "All Contracts":
                                                const AllContract(),
                                            "Post a Job":
                                                const JobPostStepOne(),
                                          }[item]!,
                                        ),
                                      );
                                      dashboardRefreshNotifier.value++;
                                    },
                                  ),
                          Divider(
                            height: 1,
                            thickness: 0.4,
                            color: Colors.grey.shade200,
                          ),

                          /// SETTINGS
                          SidebarItem(
                            icon: Icons.settings,
                            label: t('settings', fallback: 'Settings'),
                            isActive: activeMenu == "Settings",
                            onTap: () async {
                              activeSidebarItem.value = "Settings";
                              Navigator.pop(context);
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const Settings(),
                                ),
                              );
                              dashboardRefreshNotifier.value++;
                            },
                          ),
                          const SizedBox(height: 35),

                          /// LOGOUT
                          Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  logout(context);
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.black12,
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Text(
                                        "Logout",
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.red,
                                          height: 1.2,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(
                                        Icons.logout,
                                        size: 18,
                                        color: Colors.red,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "App Version V1.01",
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black12, // Dark gray
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileSection() {
    if (isProfileLoading) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            CircleAvatar(radius: 22),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 14,
                  width: 120,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Colors.black12),
                  ),
                ),
                SizedBox(height: 6),
                SizedBox(
                  height: 12,
                  width: 80,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Colors.black12),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () async {
        if (memberType == "F") {
          await Navigator.push(context, smoothRoute(const EditProfile()));
        } else {
          await Navigator.push(context, smoothRoute(const ProfileEmployer()));
        }
        dashboardRefreshNotifier.value++;
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundImage: profile?.image.isNotEmpty == true
                  ? NetworkImage(profile!.image)
                  : const AssetImage("assets/images/profileimg.png")
                        as ImageProvider,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile?.name ?? "—",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    profile?.designation ?? "—",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? badgeCount;
  final VoidCallback? onTap;
  final bool showArrow;
  final bool isExpanded;
  final bool isActive;
  final Color? fixedColor;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.label,
    this.badgeCount,
    this.onTap,
    this.showArrow = false,
    this.isExpanded = false,
    this.isActive = false,
    this.fixedColor,
  });

  @override
  Widget build(BuildContext context) {
    const Color activeColor = AppColors.primary;
    final Color color =
        fixedColor ?? (isActive ? activeColor : Color(0xFF64BE43));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: Colors.black87,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (badgeCount != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeCount.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            if (showArrow)
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: Colors.black54,
              ),
          ],
        ),
      ),
    );
  }
}

final Map<String, IconData> submenuIcons = {
  // Finance
  "Add Fund": Icons.account_balance_wallet_outlined,
  "Transaction": Icons.swap_horiz,
  "Withdraw": Icons.account_balance_outlined,
  "Invoice": Icons.receipt_long_outlined,

  // Projects
  "My Proposals": Icons.description_outlined,
  "My Offers": Icons.local_offer_outlined,
  "My Contracts": Icons.assignment_outlined,

  // ✅ Employer Projects (ADD THESE)
  "All Posting": Icons.work_outline,
  "All Offers": Icons.local_offer_outlined,
  "All Contracts": Icons.assignment_outlined,
  "Post a Job": Icons.add_circle_outline,
};

class SubmenuList extends StatelessWidget {
  final List<String> items;
  final Function(String)? onItemTap;

  const SubmenuList({super.key, required this.items, this.onItemTap});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: activeSidebarItem,
      builder: (context, activeItem, _) {
        return Column(
          children: items.map((item) {
            final bool isActive = activeItem == item;
            final Color color = isActive ? AppColors.primary : Colors.black87;

            return InkWell(
              onTap: () => onItemTap?.call(item),
              child: Padding(
                padding: const EdgeInsets.only(left: 32, top: 10, bottom: 10),
                child: Row(
                  children: [
                    Icon(
                      submenuIcons[item] ?? Icons.circle_outlined,
                      size: 18,
                      color: color,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      item,
                      style: TextStyle(
                        fontSize: 14,
                        color: color,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class SidebarProfileModel {
  final String name;
  final String designation;
  final String image;

  SidebarProfileModel({
    required this.name,
    required this.designation,
    required this.image,
  });

  factory SidebarProfileModel.fromJson(Map<String, dynamic> json) {
    final memberInfo = json['memberInfo'];

    return SidebarProfileModel(
      name: memberInfo['member_name'] ?? '',
      designation: memberInfo['member_heading'] ?? '',
      image: memberInfo['logo'] ?? '',
    );
  }
}
