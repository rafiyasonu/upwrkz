import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/widgets/cards/contract_card.dart';

import '../../../../core/widgets/cards/offer_card.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../contract/presentation/pages/contract_screen.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/all_contract_model.dart';
import '../../services/all_contract_services.dart';

class AllContract extends StatefulWidget {
  final String? contractId;
  const AllContract({Key? key, this.contractId}) : super(key: key);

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
      hasMore = false; // no more pages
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
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),
      body: Column(
        children: [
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
                  if (isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (contracts.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 30),
                        child: Text("No contracts found"),
                      ),
                    )
                  else
                    Column(
                      children: [
                        ...contracts.map((c) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ContractCard(
                              title: c.title,
                              budget: c.isHourly
                                  ? "\$${c.amount}/hr"
                                  : "\$${c.amount}",
                              date: "${c.date.day}-${c.date.month}-${c.date.year}",
                              approvalStatus: c.contractStatus,
                              approvalBg: _approvalBg(c.contractStatus),
                              approvalText: _approvalColor(c.contractStatus),
                              progressStatus: c.progressStatus,
                              progressBg: c.progressStatus == "Completed"
                                  ? const Color(0xFFBDE9F8)
                                  : const Color(0xFFD7EECE),
                              progressText: c.progressStatus == "Completed"
                                  ? const Color(0xFF02A9E5)
                                  : const Color(0xFF64BE43),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MilestoneContract(
                                      isHourly: c.isHourly,
                                      contractId: c.contractId,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }),

                        /// 🔥 Pagination loader at bottom
                        if (isFetchingMore)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: CircularProgressIndicator(),
                          ),
                      ],
                    ),


                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ---------------- TABS ----------------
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
          _loadContracts();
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
