import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/bid_card.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class MyOffers extends StatefulWidget {
  const MyOffers({Key? key}) : super(key: key);

  @override
  State<MyOffers> createState() => _MyOffersState();
}

class _MyOffersState extends State<MyOffers>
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

                  // Invitation for Bids
                  _sectionTitle("My ", "Offers"),
                  const SizedBox(height: 10),

                  OfferCard(
                    title: "Build a Website",
                    budget: "\$20/hr",
                    date: "2023-02-02 09:51:17",
                    status: "Approved",
                    statusBg: const Color(0xFFD7EECE),
                    statusColor: const Color(0xFF64BE43),
                  ),

                  OfferCard(
                    title: "Design a Website",
                    budget: "\$20/hr",
                    date: "2023-02-02 09:51:17",
                    status: "Approved",
                    statusBg: const Color(0xFFD7EECE),
                    statusColor: const Color(0xFF64BE43),
                  ),

                  OfferCard(
                    title: "Update a Website",
                    budget: "\$20/hr",
                    date: "2023-02-02 09:51:17",
                    status: "Pending",
                    statusBg: const Color(0xFFFDE6BF),
                    statusColor: const Color(0xFFFFA91D),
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

  Widget _sectionTitle(String normal, String bold) {
    return RichText(
      text: TextSpan(
        text: normal,
        style: const TextStyle(
          fontSize: 24,
          color: Colors.black,
          fontWeight: FontWeight.w600,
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


