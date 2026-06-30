import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/cards/my_contract_card.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../contract/presentation/pages/contract_screen.dart';
import '../../data/models/all_contract_model.dart';
import '../../services/all_contract_services.dart';

class AllContract extends StatefulWidget {
  final String? contractId;
  const AllContract({super.key, this.contractId});

  @override
  State<AllContract> createState() => _AllContractState();
}

class _AllContractState extends State<AllContract> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int page = 1;
  bool isFetchingMore = false;
  bool hasMore = true;

  int tabIndex = 0;
  bool isLoading = true;
  List<AllContractModel> contracts = [];
  final ScrollController _scrollController = ScrollController();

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

    final newContracts =
    await AllContractService.fetchContracts(show, page: page);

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F4F1),
      drawer: const Sidebar(),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 8, 15, 25),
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
                    t('all_contracts', fallback: "All Contracts"),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  //
                  // const Spacer(),
                  //
                  // /// Notification icon
                  // GestureDetector(
                  //   onTap: () {
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (context) => const NotificationScreen(),
                  //       ),
                  //     );
                  //   },
                  //   child: Stack(
                  //     clipBehavior: Clip.none,
                  //     children: [
                  //       Container(
                  //         height: 38,
                  //         width: 38,
                  //         decoration: const BoxDecoration(
                  //           shape: BoxShape.circle,
                  //           color: Color(0xFF1F5F1A),
                  //         ),
                  //         child: const Icon(
                  //           Icons.notifications_none,
                  //           color: Colors.white,
                  //           size: 22,
                  //         ),
                  //       ),
                  //       Positioned(
                  //         top: -2,
                  //         right: -2,
                  //         child: Container(
                  //           height: 13,
                  //           width: 13,
                  //           decoration: BoxDecoration(
                  //             color: const Color(0xFF7ED321),
                  //             shape: BoxShape.circle,
                  //             border: Border.all(
                  //               color: Colors.white,
                  //               width: 2,
                  //             ),
                  //           ),
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // )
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
                    const SizedBox(height: 25),
                    _buildTabContent(),
                  ],
                ),
              ),
            ),
          ],
        ),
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
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF64BE43) : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
          border: isActive
              ? null
              : Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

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
        ...contracts.map((c) {
          final isCompleted = c.progressStatus == "Completed";

          return Padding(
            padding: const EdgeInsets.only(bottom: 0),
            child: MyContractCard(
              title: c.title,
              budget: c.isHourly
                  ? "\$${c.amount}/hr"
                  : "\$${c.amount}",
              date: DateFormatter.formatDateTime(c.contractDate),
              isHourly: c.isHourly,
              /// Approval status
              approvalStatus: c.contractStatus,
              approvalBg: _approvalBg(c.contractStatus),
              approvalText: _approvalColor(c.contractStatus),

              /// Progress status
              progressStatus: c.progressStatus,
              progressBg: isCompleted
                  ? const Color(0xFFBDE9F8)
                  : const Color(0xFFD7EECE),
              progressText: isCompleted
                  ? const Color(0xFF02A9E5)
                  : const Color(0xFF64BE43),

              onTap: () {
                Navigator.push(
                  context,
                  smoothRoute(MilestoneContract(
                    isHourly: c.isHourly,
                    contractId: c.contractId,
                    contractName: c.title,
                  ),),
                );
              },
            ),
          );
        }),

        /// Pagination loader at bottom
        if (isFetchingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator(color: AppColors.primary,)),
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
}