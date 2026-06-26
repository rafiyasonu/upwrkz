import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../Utils/date_formatter.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/proposal_card.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../job_list/data/models/job_model.dart';
import '../../../job_list/presentation/pages/project_details.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/proposal_model.dart';
import 'package:upwrkz/Utils/sidebar_state.dart';

class ProposalsResponse {
  final List<ProposalModel> proposals;
  final int currentPage;
  final int totalPages;
  final bool hasMore;

  ProposalsResponse({
    required this.proposals,
    required this.currentPage,
    required this.totalPages,
    required this.hasMore,
  });
}

class MyProposals extends StatefulWidget {
  const MyProposals({super.key});

  @override
  State<MyProposals> createState() => _MyProposalsState();
}

class _MyProposalsState extends State<MyProposals>
    with SingleTickerProviderStateMixin {
  int selectedIndex = 0;
  late Future<List<BottomNavItem>> navItems;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Auth user for API calls
  final AuthUser _authUser = AuthUser();

  // Pagination variables
  bool isLoading = true;
  bool isLoadingMore = false;
  int currentPage = 1;
  int totalPages = 1;
  bool hasMoreData = true;
  List<ProposalModel> proposals = [];

  // Scroll controller
  final ScrollController _scrollController = ScrollController();

  // Fetch proposals with pagination data
  Future<ProposalsResponse> fetchMyProposals({int page = 1}) async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/bid_freelancer",
      data: {"page": page.toString()},
    );

    if (response["status"] == 1) {
      final data = response["response"]["data"];
      final list = data["list"] as List;
      final proposals = list.map((e) => ProposalModel.fromJson(e)).toList();

      final currentPage = int.tryParse(data["current_page"].toString()) ?? page;
      final totalPages = int.tryParse(data["total_page"].toString()) ?? 1;

      return ProposalsResponse(
        proposals: proposals,
        currentPage: currentPage,
        totalPages: totalPages,
        hasMore: currentPage < totalPages,
      );
    }

    return ProposalsResponse(
      proposals: [],
      currentPage: page,
      totalPages: 1,
      hasMore: false,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadProposals();

    // Add scroll listener for pagination
    _scrollController.addListener(_scrollListener);
    navItems = buildNavItems();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    dashboardRefreshNotifier.value++;
    super.dispose();
  }

  // Scroll listener to detect when user reaches bottom
  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      // Load more when 100px from bottom for better UX
      if (!isLoadingMore && hasMoreData) {
        _loadMoreProposals();
      }
    }
  }

  Future<void> _loadProposals() async {
    setState(() {
      isLoading = true;
    });

    final result = await fetchMyProposals(page: 1);
    setState(() {
      proposals = result.proposals;
      currentPage = result.currentPage;
      totalPages = result.totalPages;
      hasMoreData = result.hasMore;
      isLoading = false;
    });
  }

  Future<void> _loadMoreProposals() async {
    if (isLoadingMore || !hasMoreData) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final nextPage = currentPage + 1;
      final result = await fetchMyProposals(page: nextPage);

      setState(() {
        proposals.addAll(result.proposals);
        currentPage = result.currentPage;
        totalPages = result.totalPages;
        hasMoreData = result.hasMore;
      });
    } catch (e) {
      print('Error loading more proposals: $e');
    } finally {
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  Future<void> _refreshData() async {
    // Reset and reload from page 1
    await _loadProposals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1),
      extendBody: true,
      drawer: const Sidebar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(15, 38, 15, 20),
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
                  t('my_proposals', fallback: "My Proposals"),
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
                        height: 37,
                        width: 37,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF1F5F1A), // dark green background
                        ),
                        child: const Icon(
                          Icons.notifications_none,
                          color: Colors.white,
                          size: 20,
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
            child: RefreshIndicator(
              onRefresh: _refreshData,
              child: Stack(
                children: [
                  SingleChildScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // const SizedBox(height: 25),
                        //
                        // // Page info (optional - you can remove this)
                        // if (!isLoading && proposals.isNotEmpty)
                        //   Padding(
                        //     padding: const EdgeInsets.only(top: 5, bottom: 10),
                        //     child: Text(
                        //       "Page $currentPage of $totalPages • ${proposals.length} items",
                        //       style: const TextStyle(
                        //         color: Colors.grey,
                        //         fontSize: 12,
                        //       ),
                        //     ),
                        //   )
                        // else
                        //   const SizedBox(height: 10),
                        if (isLoading && proposals.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.only(top: 50),
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        else if (proposals.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 50),
                              child: Text(
                                t(
                                  'no_proposals_found',
                                  fallback: "No proposals found",
                                ),
                              ),
                            ),
                          )
                        else
                          Column(
                            children: [
                              // Existing proposals
                              ...proposals.map((item) {
                                final isHired = item.isHired;

                                return ProposalCard(
                                  title: item.title,
                                  posted:
                                      "${t('posted_on', fallback: "Posted on")} ${DateFormatter.formatDateTime(item.postedDate)}",
                                  date: DateFormatter.formatDateTime(
                                    item.bidDate,
                                  ),

                                  tag1: item.isHourly
                                      ? t('hourly', fallback: "Hourly")
                                      : item.isFixed
                                      ? t('fixed', fallback: "Fixed")
                                      : "N/A",

                                  tag1Bg: item.isHourly
                                      ? const Color(0xFFFFFBEB)
                                      : item.isFixed
                                      ? const Color(0xFFECFDF5)
                                      : Colors.grey.shade100,

                                  tag1Color: item.isHourly
                                      ? const Color(0xFFD97706)
                                      : item.isFixed
                                      ? const Color(0xFF059669)
                                      : Colors.grey.shade600,

                                  tag2: isHired
                                      ? t('hired', fallback: "Hired")
                                      : t('pending', fallback: "Pending"),
                                  tag2Bg: isHired
                                      ? const Color(0xFFECFDF5)
                                      : const Color(0xFFFFFBEB),
                                  tag2Color: isHired
                                      ? const Color(0xFF059669)
                                      : const Color(0xFFD97706),

                                  hasSubmittedProposal: true,
                                  isHired: isHired,
                                  bidAmount: item.bidAmount,
                                  budget: item.budget,

                                  onTap: () {
                                    final job = JobModel.fromProposal(item);
                                    Navigator.push(
                                      context,
                                      smoothRoute(JobDetails(job: job)),
                                    );
                                  },

                                  onSendProposal: () {
                                    final job = JobModel.fromProposal(item);
                                    Navigator.push(
                                      context,
                                      smoothRoute(JobDetails(job: job)),
                                    );
                                  },
                                );
                              }),

                              // Loading indicator for pagination
                              if (isLoadingMore)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: SizedBox(
                                    height: 50,
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                ),

                              // "No more data" message
                              if (!hasMoreData && proposals.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        t(
                                          'all_pages_loaded',
                                          fallback:
                                              "All $totalPages pages loaded",
                                        ),
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        "${proposals.length} ${t('total_proposals', fallback: "total proposals")}",
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              // Bottom padding
                              const SizedBox(height: 20),
                            ],
                          ),
                      ],
                    ),
                  ),

                  // Transparent loader overlay at bottom
                  if (isLoadingMore)
                    Positioned(
                      bottom: 20,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: const SizedBox(
                            width: 25,
                            height: 25,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String normal, String bold) {
    return RichText(
      text: TextSpan(
        text: normal,
        style: const TextStyle(
          fontSize: 22,
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
        children: [
          TextSpan(
            text: bold,
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
