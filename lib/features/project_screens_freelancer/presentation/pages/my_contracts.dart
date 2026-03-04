import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/contract/presentation/pages/contract_screen.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/widgets/cards/contract_card.dart';
import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

import '../../data/models/contract_model.dart';
import '../../services/my_contracts_service.dart';

class MyContracts extends StatefulWidget {
  final String? contractId;
  const MyContracts({Key? key, this.contractId}) : super(key: key);

  @override
  State<MyContracts> createState() => _MyContractsState();
}

class _MyContractsState extends State<MyContracts> {
  int page = 1;
  bool isFetchingMore = false;
  bool hasMore = true;

  final ScrollController _scrollController = ScrollController();

  List<ContractModel> contracts = [];

  int tabIndex = 0;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final MyContractsService _service = MyContractsService();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContracts(reset: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !isFetchingMore &&
          hasMore) {
        _loadContracts();
      }
    });
  }


  /// ---------------- LOAD CONTRACTS ----------------
  Future<void> _loadContracts({bool reset = false}) async {
    if (isFetchingMore) return;

    if (reset) {
      page = 1;
      hasMore = true;
      contracts.clear();
      setState(() => isLoading = true);
    }

    setState(() => isFetchingMore = true);

    final show = tabIndex == 0
        ? "all"
        : tabIndex == 1
        ? "pending"
        : "completed";

    final newContracts = await _service.fetchContracts(
      show: show,
      page: page,
    );

    if (newContracts.length < 10) {
      hasMore = false;
    }

    contracts.addAll(newContracts);
    page++;

    setState(() {
      isFetchingMore = false;
      isLoading = false;
    });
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
              controller: _scrollController,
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
                ],
              ),
            ),
          ),
        ],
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
          _divider(),
          _tabItem("In Progress", 1),
          _divider(),
          _tabItem("Completed", 2),
        ],
      ),
    );
  }

  Widget _tabItem(String title, int index) {
    final isActive = tabIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => tabIndex = index);
          _loadContracts(reset: true);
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

  Widget _divider() =>
      Container(width: 1, height: 25, color: Colors.black12);

  /// ---------------- TAB CONTENT ----------------
  Widget _buildTabContent() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (contracts.isEmpty) {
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
      children: [
        ...contracts.map((item) {
          final isCompleted = item.isEnded;

          final progressStatus =
          isCompleted ? "Completed" : "In Progress";

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ContractCard(
              title: item.projectTitle,
              budget: item.isHourly
                  ? "\$${item.contractAmount}/hr"
                  : "\$${item.contractAmount}",
              date: DateFormatter.formatDateTime(item.contractDate),

              /// 🔹 Approval status (keep your existing backend value)
              approvalStatus: item.contractStatus,
              approvalBg: _approvalBg(item.contractStatus),
              approvalText: _approvalColor(item.contractStatus),

              /// 🔹 Progress status
              progressStatus: progressStatus,
              progressBg: isCompleted
                  ? const Color(0xFFBDE9F8)
                  : const Color(0xFFD7EECE),
              progressText: isCompleted
                  ? const Color(0xFF02A9E5)
                  : const Color(0xFF64BE43),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MilestoneContract(
                      isHourly: item.isHourly,
                      contractId: item.contractId,
                    ),
                  ),
                );
              },
            ),
          );
        }),

        /// 🔥 Pagination loader
        if (isFetchingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: CircularProgressIndicator(),
          ),
      ],
    );
  }

  Color _approvalBg(String status) {
    switch (status) {
      case "Approved":
        return const Color(0xFFD7EECE);
      case "Pending":
        return const Color(0xFFFDE6BF);
      case "Rejected":
        return const Color(0xFFF8D7DA);
      default:
        return Colors.grey.shade300;
    }
  }

  Color _approvalColor(String status) {
    switch (status) {
      case "Approved":
        return const Color(0xFF64BE43);
      case "Pending":
        return const Color(0xFFFFA91D);
      case "Rejected":
        return const Color(0xFFD32F2F);
      default:
        return Colors.black54;
    }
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
