import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/invoice_list_card.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/title/section_title.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class Invoice extends StatefulWidget {
  const Invoice({Key? key}) : super(key: key);

  @override
  State<Invoice> createState() => _InvoiceState();
}

class _InvoiceState extends State<Invoice> {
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
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {},
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),

                  const SectionTitle(
                    normalText: "Invoice ",
                    boldText: "List",
                  ),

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
          _tabItem("Pending", 1),
          _verticalDivider(),
          _tabItem("Paid", 2),
          _verticalDivider(),
          _tabItem("Rejected", 3),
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
          InvoiceListCard(
            title: "Website Development",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Pending",
            statusBg: const Color(0xFFFDE6BF),
            statusColor: const Color(0xFFFFA91D),
          ),
          InvoiceListCard(
            title: "SEO Configuration",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Paid",
            statusBg: const Color(0xFFD7EECE),
            statusColor: const Color(0xFF64BE43),
          ),
          InvoiceListCard(
            title: "Digital Marketing",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Paid",
            statusBg: const Color(0xFFD7EECE),
            statusColor: const Color(0xFF64BE43),
          ),
          const SizedBox(height: 10),
          Center(child: Text("Load more..", style: TextStyle(color: Colors.grey, fontSize: 20),)),
        ],
      );
    }

    if (tabIndex == 1) {
      // IN PROGRESS
      return Column(
        children: [
          InvoiceListCard(
            title: "SEO Configuration",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Paid",
            statusBg: const Color(0xFFD7EECE),
            statusColor: const Color(0xFF64BE43),
          ),
          InvoiceListCard(
            title: "Digital Marketing",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Pending",
            statusBg: const Color(0xFFFDE6BF),
            statusColor: const Color(0xFFFFA91D),
          ),
          InvoiceListCard(
            title: "Website Development",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Paid",
            statusBg: const Color(0xFFD7EECE),
            statusColor: const Color(0xFF64BE43),
          ),
          const SizedBox(height: 10),
          Center(child: Text("Load more..", style: TextStyle(color: Colors.grey, fontSize: 20),)),
        ],
      );
    }

    if (tabIndex == 2) {
      // ALL
      return Column(
        children: [
          InvoiceListCard(
            title: "Website Development",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Paid",
            statusBg: const Color(0xFFD7EECE),
            statusColor: const Color(0xFF64BE43),
          ),
          InvoiceListCard(
            title: "SEO Configuration",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Paid",
            statusBg: const Color(0xFFD7EECE),
            statusColor: const Color(0xFF64BE43),
          ),
          InvoiceListCard(
            title: "Digital Marketing",
            budget: "\$20/hr",
            date: "2023-02-02 09:51:17",
            status: "Pending",
            statusBg: const Color(0xFFFDE6BF),
            statusColor: const Color(0xFFFFA91D),
          ),
          const SizedBox(height: 10),
          Center(child: Text("Load more..", style: TextStyle(color: Colors.grey, fontSize: 20),)),
        ],
      );
    }

    // COMPLETED
    return Column(
      children: [
        InvoiceListCard(
          title: "Digital Marketing",
          budget: "\$20/hr",
          date: "2023-02-02 09:51:17",
          status: "Pending",
          statusBg: const Color(0xFFFDE6BF),
          statusColor: const Color(0xFFFFA91D),
        ),
        InvoiceListCard(
          title: "Website Development",
          budget: "\$20/hr",
          date: "2023-02-02 09:51:17",
          status: "Paid",
          statusBg: const Color(0xFFD7EECE),
          statusColor: const Color(0xFF64BE43),
        ),
        InvoiceListCard(
          title: "SEO Configuration",
          budget: "\$20/hr",
          date: "2023-02-02 09:51:17",
          status: "Paid",
          statusBg: const Color(0xFFD7EECE),
          statusColor: const Color(0xFF64BE43),
        ),
        const SizedBox(height: 10),
        Center(child: Text("Load more..", style: TextStyle(color: Colors.grey, fontSize: 20),)),
      ],
    );
  }

}
