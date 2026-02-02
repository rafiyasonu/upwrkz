import 'dart:async';

import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/job_card.dart';
import '../../../../core/widgets/job_list/filter_bottom_sheet.dart';
import '../../data/models/job_model.dart';
import '../../services/job_filter_service.dart';
import '../../services/job_service.dart';

class JobList extends StatefulWidget {
  const JobList({Key? key}) : super(key: key);

  @override
  State<JobList> createState() => _JobListState();
}

class _JobListState extends State<JobList> with SingleTickerProviderStateMixin {
  String searchTerm = "";
  final TextEditingController searchCtrl = TextEditingController();
  Timer? _searchDebounce;

  String selectedSortLabel = "Relevance";
  String selectedOrderBy = "default";

  Map<String, dynamic> appliedFilters = {};

  int selectedIndex = 0; // default tab
  final navItems = buildNavItems();

  bool isLoading = true;
  bool isLoadMore = false;
  bool hasMore = true;

  int page = 1;
  bool isRefreshing = false;

  List<JobModel> jobs = [];
  final ScrollController _scrollController = ScrollController();
  
  // Track expanded job cards for tags
  final Map<String, bool> _expandedCards = {};

  @override
  void initState() {
    super.initState();
    fetchJobList();
    _scrollController.addListener(() {
      if (isLoading || isRefreshing) return;

      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        fetchJobList(loadMore: true);
      }
    });
  }

  Future<void> fetchJobList({bool loadMore = false}) async {
    if (loadMore && isLoading) return;// 🔥 ADD THIS LINE

    if (loadMore && (!hasMore || isLoadMore)) return;

    if (!loadMore) {
      page = 1;           // ✅ RESET PAGE HERE
      hasMore = true;     // ✅ RESET PAGINATION
    }

    setState(() {
      loadMore ? isLoadMore = true : isLoading = true;
    });

    try {
      final data = await JobService.fetchJobs(
        page: page,
        filters: {
          ...appliedFilters,
          if (searchTerm.isNotEmpty) "term": searchTerm,
          if (selectedOrderBy != "default") "order_by": selectedOrderBy,
        },
      );
      debugPrint("📦 API returned ${data.length} jobs (page: $page)");
      setState(() {
        if (loadMore) {
          jobs.addAll(data);
        } else {
          jobs = data;
        }

        if (data.length < 10) {
          hasMore = false;
        } else {
          page++;
        }
      });
    } catch (e) {
      debugPrint("❌ Job API Error: $e");
    } finally {
      setState(() {
        isLoading = false;
        isLoadMore = false;
      });
    }
  }

  void _openFilterSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => FilterBottomSheet(
        initialFilters: appliedFilters,
      ),
    );

    if (result != null) {
      setState(() {
        isRefreshing = true;   // 🔥
        appliedFilters = result;
        page = 1;
        jobs.clear();
        hasMore = true;
      });

      await fetchJobList();

      setState(() {
        isRefreshing = false;  // 🔥
      });
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
          child: Column(
            children: [
              // ---------------- HEADER ----------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset("assets/images/logo.png", height: 40),
                  GestureDetector(
                    child: const Icon(
                      Icons.notifications,
                      size: 26,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),

              // ---------------- SEARCH BAR ----------------
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                        ),
                        height: 44,
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.black54, size: 20),
                            const SizedBox(width: 5),
                            Expanded(
                              child: TextField(
                                controller: searchCtrl,
                                cursorColor: Colors.black45,
                                cursorHeight: 18,
                                decoration: const InputDecoration(
                                  hintText: "Search jobs",
                                  border: InputBorder.none,
                                  hintStyle: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                    height: 2.1,
                                  ),
                                ),
                                onChanged: (value) {
                                  // ⏱ Debounce
                                  if (_searchDebounce?.isActive ?? false) {
                                    _searchDebounce!.cancel();
                                  }

                                  _searchDebounce = Timer(const Duration(milliseconds: 500), () async {
                                    setState(() {
                                      searchTerm = value.trim();

                                      // 🔥 RESET LIST
                                      page = 1;
                                      jobs.clear();
                                      hasMore = true;
                                      isRefreshing = true;
                                    });

                                    await fetchJobList();

                                    setState(() {
                                      isRefreshing = false;
                                    });
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 4),
                    Theme(
                      data: Theme.of(context).copyWith(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        hoverColor: Colors.transparent,
                      ),
                      child: PopupMenuButton<String>(
                        onSelected: (value) async {
                          setState(() {
                            selectedSortLabel = value;

                            if (value == "Relevance") {
                              selectedOrderBy = "default";
                            } else if (value == "Newest") {
                              selectedOrderBy = "latest";
                            } else if (value == "Oldest") {
                              selectedOrderBy = "old";
                            }

                            // 🔥 RESET LIST
                            page = 1;
                            jobs.clear();
                            hasMore = true;
                            isRefreshing = true;
                          });

                          await fetchJobList();

                          setState(() {
                            isRefreshing = false;
                          });
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: "Relevance",
                            height: 35,
                            child: Text("Relevance"),
                          ),
                          PopupMenuItem(
                            value: "Newest",
                            height: 35,
                            child: Text("Newest"),
                          ),
                          PopupMenuItem(
                            value: "Oldest",
                            height: 35,
                            child: Text("Oldest"),
                          ),
                        ],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        offset: const Offset(0, 46),
                        color: Colors.white,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.swap_vert, size: 18, color: AppColors.primary),
                              const SizedBox(width: 4),
                              Text(
                                selectedSortLabel,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    // Filter Icon
                    GestureDetector(
                      onTap: _openFilterSheet,
                      child: const Icon(
                        Icons.sort,
                        color: AppColors.primary,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),

              // ---------------- JOB LIST ----------------
              Expanded(
                child: isLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(AppColors.primary),
                  ),
                )
                    : jobs.isEmpty
                    ? const Center(child: Text("No jobs found"))
                    : ListView.separated(
                  controller: _scrollController,
                  itemCount: jobs.length + (hasMore ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 0),
                  itemBuilder: (context, index) {
                    if (index < jobs.length) {
                      final job = jobs[index];
                      final isExpanded = _expandedCards[job.id] ?? false;

                      return JobCard(
                        job: job,
                        isExpanded: isExpanded,
                        onExpandToggle: () {
                          setState(() {
                            _expandedCards[job.id] = !isExpanded;
                          });
                        },
                      );
                    } else {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: CircularProgressIndicator(
                            valueColor:
                            AlwaysStoppedAnimation(AppColors.primary),
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}