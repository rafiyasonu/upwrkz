import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';

class MyContracts extends StatefulWidget {
  const MyContracts({Key? key}) : super(key: key);

  @override
  State<MyContracts> createState() => _MyContractsState();
}

class _MyContractsState extends State<MyContracts> {
  int selectedIndex = 0;
  final navItems = buildNavItems();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int tabIndex = 0; // 0 = All, 1 = In Progress, 2 = Completed

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),

      body: Column(
        children: [

          /// ---------- HEADER ----------
          AppHeader(
            onMenuTap: () => _scaffoldKey.currentState!.openDrawer(),
            onNotificationTap: () {},
            onLanguageTap: () {},
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),

                  _sectionTitle("My ", "Contracts"),
                  const SizedBox(height: 15),

                  /// ---------- TAB BAR ----------
                  _buildTabs(),

                  const SizedBox(height: 20),

                  /// ---------- TAB CONTENT ----------
                  _buildTabContent(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),

      /// ---------- BOTTOM NAV ----------
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) => setState(() => selectedIndex = index),
      ),
    );
  }

  /// ---------------- TAB BAR DESIGN ----------------
  Widget _buildTabs() {
    return Container(
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          _tabItem("All", 0),
          _verticalDivider(),
          _tabItem("In Progress", 1),
          _verticalDivider(),
          _tabItem("Completed", 2),
        ],
      ),
    );
  }

  Widget _tabItem(String title, int index) {
    final bool isActive = tabIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => tabIndex = index),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? AppColors.primary : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 25,
      color: Colors.black12,
    );
  }

  /// ---------------- TAB CONTENT ----------------
  Widget _buildTabContent() {
    if (tabIndex == 0) {
      // ALL
      return Column(
        children: [
          OfferCard(
            title: "Website Development",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "In Process",
            statusBg: const Color(0xFFD7EECE),
            statusColor: const Color(0xFF64BE43),
          ),
          OfferCard(
            title: "SEO Configuration",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Completed On: 2023-08-18 10:52:55",
            statusBg: const Color(0xFFBDE9F8),
            statusColor: const Color(0xFF02A9E5),
          ),
          OfferCard(
            title: "Digital Marketing",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "In Process",
            statusBg: const Color(0xFFD7EECE),
            statusColor: const Color(0xFF64BE43),
          ),
        ],
      );
    }

    if (tabIndex == 1) {
      // IN PROGRESS
      return Column(
        children: [
          OfferCard(
            title: "SEO Configuration",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Completed On: 2023-08-18 10:52:55",
            statusBg: const Color(0xFFBDE9F8),
            statusColor: const Color(0xFF02A9E5),
          ),
          OfferCard(
            title: "Digital Marketing",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "In Process",
            statusBg: const Color(0xFFD7EECE),
            statusColor: const Color(0xFF64BE43),
          ),
          OfferCard(
            title: "Website Development",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "In Process",
            statusBg: const Color(0xFFD7EECE),
            statusColor: const Color(0xFF64BE43),
          ),
        ],
      );
    }

    // COMPLETED
    return Column(
      children: [
        OfferCard(
          title: "Digital Marketing",
          budget: "\$20/hr",
          date: "2023-02-02 09:51:17",
          status: "In Process",
          statusBg: const Color(0xFFD7EECE),
          statusColor: const Color(0xFF64BE43),
        ),
        OfferCard(
          title: "Website Development",
          budget: "\$20/hr",
          date: "2023-02-02 09:51:17",
          status: "In Process",
          statusBg: const Color(0xFFD7EECE),
          statusColor: const Color(0xFF64BE43),
        ),
        OfferCard(
          title: "SEO Configuration",
          budget: "\$20/hr",
          date: "2023-02-02 09:51:17",
          status: "Completed On: 2023-08-18 10:52:55",
          statusBg: const Color(0xFFBDE9F8),
          statusColor: const Color(0xFF02A9E5),
        ),
      ],
    );
  }

  /// ---------------- TITLE WIDGET ----------------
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
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w800,
            ),
          )
        ],
      ),
    );
  }
}
