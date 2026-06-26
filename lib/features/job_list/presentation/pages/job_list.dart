import 'dart:async';

import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';

import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/job_card.dart';
import '../../../../core/widgets/job_list/filter_bottom_sheet.dart';

import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/job_model.dart';
import '../../services/job_service.dart';

class JobList extends StatefulWidget {
  const JobList({super.key});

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
    if (loadMore && isLoading) return; // 🔥 ADD THIS LINE

    if (loadMore && (!hasMore || isLoadMore)) return;

    if (!loadMore) {
      page = 1; // ✅ RESET PAGE HERE
      hasMore = true; // ✅ RESET PAGINATION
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
      builder: (_) => FilterBottomSheet(initialFilters: appliedFilters),
    );

    if (result != null) {
      setState(() {
        isRefreshing = true; // 🔥
        appliedFilters = result;
        page = 1;
        jobs.clear();
        hasMore = true;
      });

      await fetchJobList();

      setState(() {
        isRefreshing = false; // 🔥
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return true;
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF6F4F1),

        body: Column(
          children: [
            /// ---------------- HEADER ----------------
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 38, 15, 10),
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
                    t('jobs', fallback: "Jobs"),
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

            /// ---------------- SEARCH ----------------
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Colors.black54),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: searchCtrl,
                        decoration: InputDecoration(
                          hintText: t(
                            'search_jobs',
                            fallback: "Search Jobs...",
                          ),
                          border: InputBorder.none,
                        ),
                        onChanged: (value) {
                          if (_searchDebounce?.isActive ?? false) {
                            _searchDebounce!.cancel();
                          }

                          _searchDebounce = Timer(
                            const Duration(milliseconds: 500),
                            () async {
                              setState(() {
                                searchTerm = value.trim();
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
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// ---------------- JOB LIST ----------------
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(AppColors.primary),
                        ),
                      )
                    : jobs.isEmpty
                    ? Center(
                        child: Text(
                          t('no_jobs_found', fallback: "No jobs found"),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(top: 8),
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
                              onFavoriteToggle: () {
                                setState(() {
                                  job.isFav =
                                      !job.isFav; // 🔥 instant UI update
                                });
                              },
                            );
                          }

                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation(
                                  AppColors.primary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),

            /// ---------------- FOOTER (SORT + FILTER) ----------------
            Container(
              margin: const EdgeInsets.fromLTRB(15, 14, 15, 20),
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  /// Sort
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(28),
                        bottomLeft: Radius.circular(28),
                      ),
                      onTap: () async {
                        String tempSort = selectedSortLabel;

                        final value = await showModalBottomSheet<String>(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          backgroundColor: Colors.white,
                          builder: (context) {
                            return StatefulBuilder(
                              builder: (context, setModalState) {
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    12,
                                    24,
                                    24,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      /// drag handle
                                      Container(
                                        width: 36,
                                        height: 4,
                                        margin: const EdgeInsets.only(
                                          bottom: 20,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE5E7EB),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),

                                      /// title
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          t('sort', fallback: "Sort"),
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF111827),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 8),
                                      const Divider(color: Color(0xFFF3F4F6)),

                                      /// Relevance
                                      Theme(
                                        data: Theme.of(context).copyWith(
                                          unselectedWidgetColor:
                                              AppColors.primary,
                                        ),
                                        child: Column(
                                          children: [
                                            RadioListTile<String>(
                                              value: t(
                                                'relevance',
                                                fallback: "Relevance",
                                              ),
                                              groupValue: tempSort,
                                              activeColor: AppColors.primary,
                                              title: Text(
                                                t(
                                                  'relevance',
                                                  fallback: "Relevance",
                                                ),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              onChanged: (v) {
                                                setModalState(() {
                                                  tempSort = v!;
                                                });
                                              },
                                            ),

                                            /// Newest
                                            RadioListTile<String>(
                                              value: t(
                                                'newest',
                                                fallback: "Newest",
                                              ),
                                              groupValue: tempSort,
                                              activeColor: AppColors.primary,
                                              title: Text(
                                                t('newest', fallback: "Newest"),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              onChanged: (v) {
                                                setModalState(() {
                                                  tempSort = v!;
                                                });
                                              },
                                            ),

                                            /// Oldest
                                            RadioListTile<String>(
                                              value: t(
                                                'oldest',
                                                fallback: "Oldest",
                                              ),
                                              groupValue: tempSort,
                                              activeColor: AppColors.primary,
                                              title: Text(
                                                t('oldest', fallback: "Oldest"),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              onChanged: (v) {
                                                setModalState(() {
                                                  tempSort = v!;
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 15),

                                      /// Apply button
                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            elevation: 0,
                                          ),
                                          onPressed: () {
                                            Navigator.pop(context, tempSort);
                                          },
                                          child: Text(
                                            t('apply', fallback: "Apply"),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        );

                        if (value != null) {
                          setState(() {
                            selectedSortLabel = value;

                            if (value ==
                                t('relevance', fallback: "Relevance")) {
                              selectedOrderBy = "default";
                            } else if (value ==
                                t('newest', fallback: "Newest")) {
                              selectedOrderBy = "latest";
                            } else if (value ==
                                t('oldest', fallback: "Oldest")) {
                              selectedOrderBy = "old";
                            }

                            page = 1;
                            jobs.clear();
                            hasMore = true;
                            isRefreshing = true;
                          });

                          await fetchJobList();

                          setState(() {
                            isRefreshing = false;
                          });
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.swap_vert_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            t('sort_by', fallback: "Sort By"),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Container(width: 1.5, height: 20, color: Colors.white24),

                  /// Filter
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(28),
                        bottomRight: Radius.circular(28),
                      ),
                      onTap: _openFilterSheet,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.tune_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            t('filter', fallback: "Filter"),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
