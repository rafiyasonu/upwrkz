import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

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
  bool isLoading = false;

  List<dynamic> inProgressContracts = [];
  int currentPage = 1;
  bool isLoadingContracts = false;
  bool hasMoreContracts = true;

  Future<void> _fetchInProgressContracts({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      hasMoreContracts = true;
      inProgressContracts.clear();
    }

    if (isLoadingContracts || !hasMoreContracts) return;

    setState(() {
      isLoadingContracts = true;
    });

    try {
      // Fetch stored member data
      final stored = await AuthUser().getMemberData();

      print("📌 Stored Member Data → $stored");

      // Correct key
      final memberId = stored?["user_id"];

      print("🔎 Extracted memberId = $memberId");

      if (memberId == null) {
        print("❌ member_id is NULL in stored data");
        setState(() => isLoadingContracts = false);
        return;
      }

      // -------------------------
      // FIXED API ENDPOINT STRING
      // -------------------------
      final apiendpoint ="/project/project_freelancer?user_id=$memberId&section=activecontract&page=$currentPage";

      print("🔍 API URL → $apiendpoint");

      // API CALL
      final response = await AuthUser().callApi(
        method:"GET",
        api: apiendpoint,
      );

      print("🌍 API Response: $response");

      if (response["status"] == 1 &&
          response["response"]?["data"] != null) {

        final data = response["response"]["data"];

        final List<dynamic> newProjects = data["all_projects"] ?? [];
        final int totalPages = data["total_page"] ?? 1;

        print("📄 Loaded page $currentPage → ${newProjects.length} items");

        setState(() {
          inProgressContracts.addAll(newProjects);
          currentPage++;

          if (currentPage > totalPages) {
            hasMoreContracts = false;
          }
        });

      } else {
        print("❌ API Error: ${response["response"]?["errors"]}");
      }

    } catch (e) {
      print("❌ Exception: $e");
    }

    setState(() {
      isLoadingContracts = false;
    });
  }


  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
      ),
    );
  }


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
        onTap: () {
          setState(() {
            tabIndex = index;
          });

          if (index == 1) {
            _fetchInProgressContracts();
          }
        },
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
      // Show a loader if data is still loading AND no data yet
      if (isLoadingContracts && inProgressContracts.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.only(top: 40),
            child: CircularProgressIndicator(),
          ),
        );
      }

      // No data found
      if (inProgressContracts.isEmpty) {
        return const Padding(
          padding: EdgeInsets.only(top: 30),
          child: Center(
            child: Text(
              "No active contracts found",
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ),
        );
      }

      // Show loaded contracts
      return Column(
        children: [
          ...inProgressContracts.map((item) {
            return OfferCard(
              title: item["project_title"] ?? item["title"] ?? "No Title",
              budget: item["budget"]?.toString() ?? "-",
              date: item["created_at"] ?? item["date"] ?? "-",
              status: "In Process",
              statusBg: const Color(0xFFD7EECE),
              statusColor: const Color(0xFF64BE43),
            );
          }).toList(),

          // Pagination loader
          if (isLoadingContracts)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: CircularProgressIndicator(),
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
