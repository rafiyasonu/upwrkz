import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/activity_feed_screen.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/milestone_contract.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/activity_card.dart';
import '../../../../core/widgets/cards/bid_card.dart';
import '../../../../core/widgets/cards/contract_card.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class EmployerDashboard extends StatefulWidget {
  const EmployerDashboard({Key? key}) : super(key: key);

  @override
  State<EmployerDashboard> createState() => _EmployerDashboardState();
}

class _EmployerDashboardState extends State<EmployerDashboard>
    with SingleTickerProviderStateMixin {

  int selectedIndex = 0; // Profile tab active by default
  final navItems = buildNavItems();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // green background
      drawer: const Sidebar(),
      body: Column(
        children: [

          // --- REUSABLE HEADER ---
          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer(); // <<< OPEN SIDEBAR
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _infoCard(
                        imagePath: "assets/images/money2.png",
                        title: "Open Contracts",
                        amount: "64",
                      ),
                      _infoCard(
                        imagePath: "assets/images/money5.png",
                        title: "Close Contracts",
                        amount: "39",
                      ),
                      _infoCard(
                        imagePath: "assets/images/money1.png",
                        title: "Total Spent Money",
                        amount: "\$NaN",
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // Activity Feed
                  _sectionTitle("Activity ", "Feed"),
                  const SizedBox(height: 10),
                  ActivityCard(
                    title: 'You got a new offer for..',
                    profile: 'assets/images/profileimg.png',
                    message: 'Work',
                    date: '2023-02-02 09:51:17',
                    timeAgo: '1 Month ago',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ActivityFeedScreen(),
                        ),
                      );
                    },
                  ),

                  ActivityCard(
                    title: 'A new offer from TCS',
                    profile: 'assets/images/profileimg.png',
                    message: 'Work',
                    date: '2023-02-02 09:51:17',
                    timeAgo: '1 Month ago',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ActivityFeedScreen(),
                        ),
                      );
                    },
                  ),

                  ActivityCard(
                    title: 'Chance to earn more..',
                    profile: 'assets/images/profileimg.png',
                    message: 'Work',
                    date: '2023-02-02 09:51:17',
                    timeAgo: '1 Month ago',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ActivityFeedScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 10),

                  // Recent Contracts
                  _sectionTitle("Recent ", "Contracts"),
                  const SizedBox(height: 10),

                  ContractCard(
                    title: 'Website Development',
                    budget: '\$20.00',
                    date: '2023-02-02 09:51:17',
                    status: 'In Process',
                    statusBg: const Color(0xFFD7EECE),
                    statusText: const Color(0xFF64BE43),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MilestoneContract(),
                        ),
                      );
                    },
                  ),

                  ContractCard(
                    title: 'Digital Marketing',
                    budget: '\$20.00',
                    date: '2023-02-02 09:51:17',
                    status: "Completed On: 2023-02-02 09:51:17",
                    statusBg: const Color(0xFFBDE9F8),
                    statusText: const Color(0xFF02A9E5),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MilestoneContract(),
                        ),
                      );
                    },
                  ),

                  ContractCard(
                    title: 'SEO Configuration',
                    budget: '\$20.00',
                    date: '2023-02-02 09:51:17',
                    status: 'In Process',
                    statusBg: const Color(0xFFD7EECE),
                    statusText: const Color(0xFF64BE43),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MilestoneContract(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom navigation with centered action button
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) {
          setState(() => selectedIndex = index);
        },
      ),


    );
  }


  Widget _statItem(String title, String value, String icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 6,
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.asset(icon, width: 26, height: 26),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }


  Widget _sectionTitle(String normal, String bold) {
    return RichText(
      text: TextSpan(
        text: normal,
        style: const TextStyle(
          fontSize: 22,
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
        children: [
          TextSpan(
            text: bold,
            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
          )
        ],
      ),
    );
  }

  Widget _infoCard({
    required String imagePath,   // <-- replaced IconData with imagePath
    required String title,
    required String amount,
  }) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Image.asset(
            imagePath,
            height: 28,
            width: 28,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

}


