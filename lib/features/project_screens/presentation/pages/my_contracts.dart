import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

import '../../data/models/contract_model.dart';
import '../../services/my_contracts_service.dart';

class MyContracts extends StatefulWidget {
  const MyContracts({Key? key}) : super(key: key);

  @override
  State<MyContracts> createState() => _MyContractsState();
}

class _MyContractsState extends State<MyContracts> {
  int selectedIndex = 0;
  int tabIndex = 0; // 0 = All, 1 = In Progress, 2 = Completed

  final navItems = buildNavItems();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final MyContractsService _service = MyContractsService();

  bool isLoading = true;

  List<ContractModel> allContracts = [];
  List<ContractModel> inProgressContracts = [];
  List<ContractModel> completedContracts = [];

  @override
  void initState() {
    super.initState();
    _loadContracts("all");
  }

  /// ---------------- LOAD CONTRACTS ----------------
  Future<void> _loadContracts(String show) async {
    setState(() => isLoading = true);

    try {
      if (show == "all") {
        final pending = await _service.fetchContracts(show: "pending");
        final completed = await _service.fetchContracts(show: "completed");

        final merged = <ContractModel>[];

        merged.addAll(pending);
        merged.addAll(completed);

        merged.sort((a, b) {
          return DateTime.parse(b.contractDate)
              .compareTo(DateTime.parse(a.contractDate));
        });


        setState(() {
          allContracts = merged;
        });
      } else if (show == "pending") {
        inProgressContracts = await _service.fetchContracts(show: "pending");
      } else {
        completedContracts = await _service.fetchContracts(show: "completed");
      }
    } catch (e) {
      debugPrint("❌ Contract Load Error: $e");
    }

    setState(() => isLoading = false);
  }

  /// ---------------- UI ----------------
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
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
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
                  _buildTabs(),
                  const SizedBox(height: 20),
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

  /// ---------------- TAB BAR ----------------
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
          setState(() => tabIndex = index);

          if (index == 0) _loadContracts("all");
          if (index == 1) _loadContracts("pending");
          if (index == 2) _loadContracts("completed");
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
    return Container(width: 1, height: 25, color: Colors.black12);
  }

  /// ---------------- TAB CONTENT ----------------
  Widget _buildTabContent() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final list = tabIndex == 0
        ? allContracts
        : tabIndex == 1
        ? inProgressContracts
        : completedContracts;

    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 30),
        child: Center(
          child: Text(
            "No contracts found",
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      children: list.map((item) {
        final isCompleted = item.isEnded;

        return OfferCard(
          title: item.projectTitle,
          budget: item.isHourly
              ? "\$${item.contractAmount}/hr"
              : "\$${item.contractAmount}",
          date: DateFormatter.formatDateTime(item.contractDate),
          status: isCompleted ? "Completed" : "In Progress",
          statusBg: isCompleted
              ? const Color(0xFFBDE9F8)
              : const Color(0xFFD7EECE),
          statusColor: isCompleted
              ? const Color(0xFF02A9E5)
              : const Color(0xFF64BE43),
        );
      }).toList(),
    );
  }

  /// ---------------- TITLE ----------------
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
          ),
        ],
      ),
    );
  }
}