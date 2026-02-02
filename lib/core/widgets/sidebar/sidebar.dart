import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/Resolution/dispute_list.dart';
import 'package:upwrkz/features/authentication/presentation/pages/login.dart';
import 'package:upwrkz/features/chatboat/presentation/pages/chat_list_screen.dart';
import 'package:upwrkz/features/finance_screens/presentation/pages/invoice.dart';
import 'package:upwrkz/features/finance_screens/presentation/pages/transaction.dart';
import 'package:upwrkz/features/finance_screens/presentation/pages/widthraw.dart';
import 'package:upwrkz/features/project_screens_employer/presentation/pages/all_contract.dart';
import 'package:upwrkz/features/project_screens_employer/presentation/pages/all_offers.dart';
import 'package:upwrkz/features/project_screens_employer/presentation/pages/all_posting.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/favorite.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/settings.dart';

import '../../../Utils/auth_user.dart';
import '../../../Utils/sidebar_state.dart';
import '../../../core/session/session.dart';

import '../../../features/bottom_navigation/base_nav_screen.dart';
import '../../../features/finance_screens/presentation/pages/add_fund.dart';
import '../../../features/job_post/presentation/pages/job_post_step_one.dart';
import '../../../features/project_screens_freelancer/presentation/pages/my_contracts.dart';
import '../../../features/project_screens_freelancer/presentation/pages/my_offers.dart';
import '../../../features/project_screens_freelancer/presentation/pages/my_proposals.dart';
import '../../../features/sidebar_menu_screens/presentation/pages/reviews.dart';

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
        
        // Your structure: {status: 1, response: {data: {...}}}
        if (memberData["status"] == 1 && 
            memberData["response"] != null && 
            memberData["response"]["data"] != null) {
          
          final userData = memberData["response"]["data"];
          print('Loaded user data from storage: $userData');
          
          setState(() {
            profile = SidebarProfileModel(
              name: userData['profile_name'] ?? 'No Name',
              designation: '', // You might need to store designation separately
              image: userData['logo'] ?? ''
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
          
          extractedMemberType = memberData["response"]["data"]["member_type"];
          print('Extracted member_type from data: $extractedMemberType');
        }
        
        setState(() {
          // Use the extracted member_type first, fallback to stored member_type
          this.memberType = extractedMemberType ?? storedMemberType;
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
    await prefs.remove('member_data');
    await prefs.remove('member_type');
    userSession.isFreelancer.value = false;
    activeSidebarItem.value = "";
    Navigator.of(context).pop();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const Login()),
      (route) => false,
    );
  }

  

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: activeSidebarItem,
      builder: (context, activeMenu, _) {
        return Drawer(
          width: 300,
          backgroundColor: Colors.white,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// HEADER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset("assets/images/logo.png", height: 32),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          size: 28,
                          color: AppColors.primary,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  /// PROFILE
                  _buildProfileSection(),
                  const SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          /// DASHBOARD
                          SidebarItem(
                            icon: Icons.dashboard_outlined,
                            label: "Dashboard",
                            isActive: activeMenu == "Dashboard",
                            onTap: () {
                              activeSidebarItem.value = "Dashboard";
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const BaseNavScreen(initialIndex: 0),
                                ),
                              );
                            },
                          ),

                          /// MESSAGE
                          SidebarItem(
                            icon: Icons.message_outlined,
                            label: "Message",
                            isActive: activeMenu == "Message",
                            onTap: () {
                              activeSidebarItem.value = "Message";
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ChatListScreen(),
                                ),
                              );
                            },
                          ),

                          /// NOTIFICATIONS
                          ValueListenableBuilder<int>(
                            valueListenable: notificationCount,
                            builder: (_, count, __) {
                              return SidebarItem(
                                icon: Icons.notifications_none,
                                label: "Notifications",
                                badgeCount: count > 0 ? count : null,
                                isActive: activeMenu == "Notifications",
                                onTap: () {
                                  activeSidebarItem.value = "Notifications";
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const NotificationScreen(),
                                    ),
                                  );
                                },
                              );
                            },
                          ),

                          /// FAVORITE
                          SidebarItem(
                            icon: Icons.favorite_border,
                            label: "Favorite",
                            isActive: activeMenu == "Favorite",
                            onTap: () {
                              activeSidebarItem.value = "Favorite";
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const Favorite(),
                                ),
                              );
                            },
                          ),
                            /// FAVORITE
                          SidebarItem(
                            icon: Icons.favorite_border,
                            label: "Resolutions",
                            isActive: activeMenu == "Resolutions",
                            onTap: () {
                              activeSidebarItem.value = "Resolutions";
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const DisputeList(),
                                ),
                              );
                            },
                          ),

                          /// REVIEWS
                          ValueListenableBuilder<int>(
                            valueListenable: reviewCount,
                            builder: (_, count, __) {
                              return SidebarItem(
                                icon: Icons.star_border,
                                label: "Reviews",
                                badgeCount: count > 0 ? count : null,
                                isActive: activeMenu == "Reviews",
                                onTap: () {
                                  activeSidebarItem.value = "Reviews";
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const Reviews(),
                                    ),
                                  );
                                },
                              );
                            },
                          ),

                          /// FINANCE
                          SidebarItem(
                            icon: Icons.bar_chart_outlined,
                            label: "Finance",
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
                              onItemTap: (item) {
                                activeSidebarItem.value = item;
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => {
                                      "Add Fund": const AddFund(),
                                      "Transaction": const Transaction(),
                                      "Withdraw": const Withdraw(),
                                      "Invoice": const Invoice(),
                                    }[item]!,
                                  ),
                                );
                              },
                            ),

                          /// PROJECTS
                          /// PROJECTS
                          SidebarItem(
                            icon: Icons.insert_drive_file_outlined,
                            label: "Projects",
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
                                    onItemTap: (item) {
                                      activeSidebarItem.value = item;
                                      Navigator.pop(context);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => {
                                            "My Proposals": const MyProposals(),
                                            "My Offers": const MyOffers(),
                                            "My Contracts": const MyContracts(),
                                          }[item]!,
                                        ),
                                      );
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
                                    onItemTap: (item) {
                                      activeSidebarItem.value = item;
                                      Navigator.pop(context);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => {
                                            "All Posting":
                                                const AllPosting(), // 👈 adjust if needed
                                            "All Offers":
                                                const AllOffers(), // employer version if exists
                                            "All Contracts":
                                                const AllContract(), // employer version if exists
                                            "Post a Job":
                                                const JobPostStepOne(), // 🚫 no bottom nav
                                          }[item]!,
                                        ),
                                      );
                                    },
                                  ),

                          const SizedBox(height: 10),
                          const Divider(),
                          
                          /// SETTINGS
                          SidebarItem(
                            icon: Icons.settings,
                            label: "Settings",
                            isActive: activeMenu == "Settings",
                            onTap: () {
                              activeSidebarItem.value = "Settings";
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const Settings(),
                                ),
                              );
                            },
                          ),
                       
                          /// LOGOUT
                          SidebarItem(
                            icon: Icons.logout,
                            label: "Logout",
                            fixedColor: Colors.red,
                            onTap: () {
                              logout(context);
                            },
                          ),

                          const SizedBox(height: 20),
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
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            CircleAvatar(radius: 26),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 14, width: 120, child: DecoratedBox(decoration: BoxDecoration(color: Colors.black12))),
                SizedBox(height: 6),
                SizedBox(height: 12, width: 80, child: DecoratedBox(decoration: BoxDecoration(color: Colors.black12))),
              ],
            ),
          ],
        ),
      );
    }

    return Row(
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
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        )
      ],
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
    final Color color = fixedColor ?? (isActive ? activeColor : Colors.black87);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w500,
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