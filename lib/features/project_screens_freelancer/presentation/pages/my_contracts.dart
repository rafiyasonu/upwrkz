import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/contract/presentation/pages/contract_screen.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/cards/my_contract_card.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

import '../../data/models/contract_model.dart';
import '../../services/my_contracts_service.dart';
import 'package:upwrkz/Utils/sidebar_state.dart';

class MyContracts extends StatefulWidget {
  final String? contractId;
  const MyContracts({super.key, this.contractId});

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

  @override
  void dispose() {
    _scrollController.dispose();
    dashboardRefreshNotifier.value++;
    super.dispose();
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

    final newContracts = await _service.fetchContracts(show: show, page: page);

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
      backgroundColor: Color(0xFFF6F4F1),
      drawer: const Sidebar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 35, 15, 25),
            child: Row(
              children: [
                /// Back
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(
                    Icons.arrow_back,
                    size: 24,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(width: 12),

                /// Title
                Text(
                  t('my_contracts', fallback: "My Contracts"),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const Spacer(),

                /// Notification icon
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      smoothRoute(const NotificationScreen()),
                    );
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 38,
                        width: 38,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF1F5F1A), // dark green background
                        ),
                        child: const Icon(
                          Icons.notifications_none,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),

                      /// Notification Dot
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          height: 13,
                          width: 13,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7ED321), // light green
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTabs(),
                  const SizedBox(height: 18),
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
    return Row(
      children: [
        _tabItem(t('all', fallback: "All"), 0),
        const SizedBox(width: 10),
        _tabItem(t('in_progress', fallback: "In Progress"), 1),
        const SizedBox(width: 10),
        _tabItem(t('completed', fallback: "Completed"), 2),
      ],
    );
  }

  Widget _tabItem(String title, int index) {
    final bool isActive = tabIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() => tabIndex = index);
        _loadContracts(reset: true);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF64BE43) : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
          border: isActive ? null : Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 25, color: Colors.black12);

  /// ---------------- TAB CONTENT ----------------
  Widget _buildTabContent() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 40),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (contracts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 30),
        child: Center(
          child: Text(
            t('no_contracts_found', fallback: "No contracts found"),
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      children: [
        ...contracts.map((item) {
          final isCompleted = item.isEnded;

          final progressStatus = isCompleted
              ? t('completed', fallback: "Completed")
              : t('in_progress', fallback: "In Progress");

          return Padding(
            padding: const EdgeInsets.only(bottom: 0),
            child: MyContractCard(
              title: item.projectTitle,
              budget: item.isHourly
                  ? "\$${item.contractAmount}/hr"
                  : "\$${item.contractAmount}",
              date: DateFormatter.formatDateTime(item.contractDate),
              isHourly: item.isHourly,

              /// 🔹 Approval status (keep your existing backend value)
              approvalStatus: _getApprovalStatusText(item.contractStatus),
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
                  smoothRoute(
                    MilestoneContract(
                      isHourly: item.isHourly,
                      contractId: item.contractId,
                      contractName: item.projectTitle,
                      contractStatus: item.contractStatus,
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
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
      ],
    );
  }

  String _getApprovalStatusText(String status) {
    switch (status) {
      case "1":
        return t('approved', fallback: "Approved");
      case "0":
        return t('pending', fallback: "Pending");
      case "2":
        return t('rejected', fallback: "Rejected");
      default:
        return status;
    }
  }

  Color _approvalBg(String status) {
    switch (status) {
      case "Approved":
      case "1":
        return const Color(0xFFD7EECE);
      case "Pending":
      case "0":
        return const Color(0xFFFDE6BF);
      case "Rejected":
      case "2":
        return const Color(0xFFF8D7DA);
      default:
        return Colors.grey.shade300;
    }
  }

  Color _approvalColor(String status) {
    switch (status) {
      case "Approved":
      case "1":
        return const Color(0xFF64BE43);
      case "Pending":
      case "0":
        return const Color(0xFFFFA91D);
      case "Rejected":
      case "2":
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
