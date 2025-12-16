import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/chatboat/presentation/pages/chat_list_screen.dart';
import 'package:upwrkz/features/finance_screens/presentation/pages/invoice.dart';
import 'package:upwrkz/features/finance_screens/presentation/pages/transaction.dart';
import 'package:upwrkz/features/finance_screens/presentation/pages/widthraw.dart';
import 'package:upwrkz/features/project_screens/presentation/pages/my_contracts.dart';
import 'package:upwrkz/features/project_screens/presentation/pages/my_offers.dart';
import 'package:upwrkz/features/project_screens/presentation/pages/my_proposals.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/favorite.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/notification.dart';
import 'package:upwrkz/features/sidebar_menu_screens/presentation/pages/settings.dart';

import '../../../features/dashboard/presentation/pages/freelancer_dashboard.dart';
import '../../../features/finance_screens/presentation/pages/add_fund.dart';
import '../../../features/sidebar_menu_screens/presentation/pages/reviews.dart';

class Sidebar extends StatefulWidget {
  const Sidebar({super.key});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  String expandedMenu = ""; // which menu is expanded

  void toggleMenu(String menu) {
    setState(() {
      expandedMenu = expandedMenu == menu ? "" : menu;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 300,
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ---------------------------------------
              // HEADER
              // ---------------------------------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset("assets/images/logo.png", height: 32),
                  IconButton(
                    icon: const Icon(Icons.close,
                        size: 28, color: Color(0xFF27AE60)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ---------------------------------------
              // PROFILE
              // ---------------------------------------
              Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundImage: AssetImage("assets/images/profileimg.png"),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Rafiya Sheikh",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600)),
                      SizedBox(height: 3),
                      Text("Mobile App Developer",
                          style: TextStyle(fontSize: 13, color: Colors.black54)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // ---------------------------------------
              // SEARCH BOX
              // ---------------------------------------
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                height: 45,
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: const [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Search jobs",
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.black54),
                        ),
                      ),
                    ),
                    Icon(Icons.search, color: Colors.black54),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // ---------------------------------------
              // MENU ITEMS (NORMAL)
              // ---------------------------------------

              /// --- Menu Items ---
              SidebarItem(
                icon: Icons.dashboard_outlined,
                label: "Dashboard",
                onTap: () {
                  Navigator.pop(context); // close sidebar first
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FreelancerDashboard(),
                    ),
                  );
                },
              ),

              SidebarItem(
                icon: Icons.message_outlined,
                label: "Message",
                onTap: () {
                  Navigator.pop(context); // close sidebar first
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChatListScreen(),
                    ),
                  );
                },
              ),

              SidebarItem(
                icon: Icons.notifications_none,
                label: "Notifications",
                badgeCount: 3,
                color: Color(0xFF27AE60),
                onTap: () {
                  Navigator.pop(context); // close sidebar first
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationScreen(),
                    ),
                  );
                },
              ),

              SidebarItem(
                icon: Icons.favorite_border,
                label: "Favorite",
                onTap: () {
                  Navigator.pop(context); // close sidebar first
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Favorite(),
                    ),
                  );
                },
              ),

              SidebarItem(
                icon: Icons.star_border,
                label: "Reviews",
                badgeCount: 209,
                color: Color(0xFF27AE60),
                onTap: () {
                  Navigator.pop(context); // close sidebar first
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Reviews(),
                    ),
                  );
                },
              ),

              // ---------------------------------------
              // FINANCE (WITH SUBMENU)
              // ---------------------------------------
              SidebarItem(
                icon: Icons.bar_chart_outlined,
                label: "Finance",
                onTap: () => toggleMenu("finance"),
                showArrow: true,
                isExpanded: expandedMenu == "finance",
              ),

              if (expandedMenu == "finance")
              SubmenuList(
                items: const [
                  "Add Fund",
                  "Transaction",
                  "Withdraw",
                  "Invoice"
                ],
                onItemTap: (item) {
                  if (item == "Add Fund") {
                    Navigator.pop(context); // closes sidebar
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddFund(),
                      ),
                    );
                  }
                  if (item == "Transaction") {
                    Navigator.pop(context); // closes sidebar
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Transaction(),
                      ),
                    );
                  }
                  if (item == "Withdraw") {
                    Navigator.pop(context); // closes sidebar
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Withdraw(),
                      ),
                    );
                  }
                  if (item == "Invoice") {
                    Navigator.pop(context); // closes sidebar
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Invoice(),
                      ),
                    );
                  }
                },
              ),

              // ---------------------------------------
              // PROJECTS (WITH SUBMENU)
              // ---------------------------------------
              SidebarItem(
                icon: Icons.insert_drive_file_outlined,
                label: "Projects",
                onTap: () => toggleMenu("projects"),
                showArrow: true,
                isExpanded: expandedMenu == "projects",
              ),

              if (expandedMenu == "projects")
                SubmenuList(
                  items: const [
                    "My Proposals",
                    "My Offers",
                    "My Contracts",
                  ],
                  onItemTap: (item) {
                    if (item == "My Proposals") {
                      Navigator.pop(context); // closes sidebar
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyProposals(),
                        ),
                      );
                    }
                    if (item == "My Offers") {
                      Navigator.pop(context); // closes sidebar
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyOffers(),
                        ),
                      );
                    }
                    if (item == "My Contracts") {
                      Navigator.pop(context); // closes sidebar
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyContracts(),
                        ),
                      );
                    }

                    // Add other items if needed
                  },
                ),


              const SizedBox(height: 20),
              Divider(),

              // ---------------------------------------
              // SETTINGS (WITH SUBMENU)
              // ---------------------------------------
              SidebarItem(
                icon: Icons.dashboard_outlined,
                label: "Settings",
                onTap: () {
                  Navigator.pop(context); // close sidebar first
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Settings(),
                    ),
                  );
                },
              ),

              SidebarItem(
                icon: Icons.logout,
                label: "Logout",
                color: Colors.orange,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? badgeCount;
  final Color? color;
  final VoidCallback? onTap;
  final bool showArrow;
  final bool isExpanded;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.label,
    this.badgeCount,
    this.color,
    this.onTap,
    this.showArrow = false,
    this.isExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: color ?? Colors.black87),
            const SizedBox(width: 14),

            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: color ?? Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),

            const Spacer(),

            if (badgeCount != null)
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: color ?? Colors.grey,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeCount.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),

            if (showArrow)
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: Colors.black54,
              ),
          ],
        ),
      ),
    );
  }
}

class SubmenuList extends StatelessWidget {
  final List<String> items;
  final Function(String item)? onItemTap;

  const SubmenuList({
    super.key,
    required this.items,
    this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.map((item) {
        return InkWell(
          onTap: () {
            if (onItemTap != null) {
              onItemTap!(item);
            }
          },
          child: Padding(
            padding: const EdgeInsets.only(left: 45, top: 10, bottom: 10),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 7, color: Colors.black54),
                const SizedBox(width: 10),
                Text(
                  item,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

