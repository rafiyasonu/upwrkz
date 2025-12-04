import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/activity_feed.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/activity_card.dart';
import '../../../../core/widgets/cards/bid_card.dart';
import '../../../../core/widgets/cards/contract_card.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';

class FreelancerDashboard extends StatefulWidget {
  const FreelancerDashboard({Key? key}) : super(key: key);

  @override
  State<FreelancerDashboard> createState() => _FreelancerDashboardState();
}

class _FreelancerDashboardState extends State<FreelancerDashboard>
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
            onNotificationTap: () {},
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

                  // ------------------------------
                  // STATS GRID
                  // ------------------------------
                  _statsGrid(),

                  const SizedBox(height: 20),

                  // Invitation for Offer
                  _sectionTitle("Invitation for ", "offer"),
                  const SizedBox(height: 10),
                  OfferCard(
                    title: "Build a Website",
                    budget: "\$20/hr",
                    date: "2023-02-02 09:51:17",
                    status: "Pending",
                    statusBg: const Color(0xFFFDE6BF),
                    statusColor: const Color(0xFFFFA91D),
                  ),

                  OfferCard(
                    title: "Design a Website",
                    budget: "\$20/hr",
                    date: "2023-02-02 09:51:17",
                    status: "Pending",
                    statusBg: const Color(0xFFFDE6BF),
                    statusColor: const Color(0xFFFFA91D),
                  ),

                  OfferCard(
                    title: "Update a Website",
                    budget: "\$20/hr",
                    date: "2023-02-02 09:51:17",
                    status: "Pending",
                    statusBg: const Color(0xFFFDE6BF),
                    statusColor: const Color(0xFFFFA91D),
                  ),

                  const SizedBox(height: 10),

                  // Invitation for Bids
                  _sectionTitle("Invitation for ", "Bids"),
                  const SizedBox(height: 10),

                  BidCard(
                    title: "Whatsapp marketing tool..",
                    posted: 'Posted 3 years ago',
                    date: "2023-02-02 09:51:17",
                    tag1: 'Fixed',
                    tag1Bg: const Color(0xFFD7EECE),
                    tag1Color: const Color(0xFF64BE43),
                    tag2: 'Already Bid',
                    tag2Bg: const Color(0xFFD7EECE),
                    tag2Color: const Color(0xFF64BE43),
                  ),

                  BidCard(
                    title: "Website design and..",
                    posted: 'Posted 3 years ago',
                    date: "2023-02-02 09:51:17",
                    tag1: 'Hourly',
                    tag1Bg: const Color(0xFFFDE6BF),
                    tag1Color: const Color(0xFFFFA91D),
                    tag2: 'Already Bid',
                    tag2Bg: const Color(0xFFD7EECE),
                    tag2Color: const Color(0xFF64BE43),
                  ),

                  BidCard(
                    title: "App building",
                    posted: 'Posted 3 years ago',
                    date: "2023-02-02 09:51:17",
                    tag1: 'Already Bid',
                    tag1Bg: const Color(0xFFD7EECE),
                    tag1Color: const Color(0xFF64BE43),
                    tag2: 'Pending',
                    tag2Bg: const Color(0xFFFDE6BF),
                    tag2Color: const Color(0xFFFFA91D),
                  ),

                  const SizedBox(height: 10),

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
                          builder: (_) => const ActivityFeed(),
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
                          builder: (_) => const ActivityFeed(),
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
                          builder: (_) => const ActivityFeed(),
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
                  ),

                  ContractCard(
                    title: 'Digital Marketing',
                    budget: '\$20.00',
                    date: '2023-02-02 09:51:17',
                    status: "Completed On: 2023-02-02 09:51:17",
                    statusBg: const Color(0xFFBDE9F8),
                    statusText: const Color(0xFF02A9E5),
                  ),

                  ContractCard(
                    title: 'SEO Configuration',
                    budget: '\$20.00',
                    date: '2023-02-02 09:51:17',
                    status: 'In Process',
                    statusBg: const Color(0xFFD7EECE),
                    statusText: const Color(0xFF64BE43),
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

  // ---------------------------
  // COMPONENTS
  // ---------------------------

  Widget _statsGrid() {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.2,
      children: [
        _statItem("Total Earned", "\$NaN", "assets/images/money1.png"),
        _statItem("Total Contacts", "60", "assets/images/money2.png"),
        _statItem("Total Offers", "72", "assets/images/money3.png"),
        _statItem("Working Hours", "312.52", "assets/images/money4.png"),
      ],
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
          fontSize: 19,
          color: Colors.black,
          fontWeight: FontWeight.w700,
        ),
        children: [
          TextSpan(
            text: bold,
            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w800),
          )
        ],
      ),
    );
  }

}


