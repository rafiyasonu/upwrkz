import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/activity_feed_screen.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../bottom_navigation/base_nav_screen.dart';
import '../../../edit_project/edit_project.dart';
import '../../../job_list/presentation/pages/project_details_employer.dart';
import '../../data/models/all_posting_model.dart';

class AllPosting extends StatefulWidget {
  const AllPosting({super.key});

  @override
  State<AllPosting> createState() => _AllPostingState();
}

class _AllPostingState extends State<AllPosting> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  static final AuthUser _auth = AuthUser();

  List<AllPostingModel> projects = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  bool hasMore = true;
  int currentPage = 1;
  int totalPages = 1;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchMyProjects();
    _setupScrollListener();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      // Trigger when user is near the bottom (about 100 pixels from bottom)
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        if (hasMore && !isLoadingMore) {
          _loadMoreProjects();
        }
      }
    });
  }

  Future<void> fetchMyProjects({int page = 1}) async {
    setState(() {
      isLoading = true;
      currentPage = page;
    });

    try {
      final response = await _auth.callApi(
        method: "GET",
        api: "/project/myproject",
        data: {"page": page.toString()},
        requireAuth: true,
      );

      if (response != null && response["status"] == 1) {
        final data = response["response"]["data"];
        final list = data["list"] as List;
        final fetchedProjects = list
            .map((e) => AllPostingModel.fromJson(e))
            .toList();

        // Get pagination info from API response
        final totalPage = data["total_page"] ?? 1;
        final apiCurrentPage =
            int.tryParse(data["current_page"].toString()) ?? 1;

        totalPages = totalPage;
        currentPage = apiCurrentPage;

        setState(() {
          if (page == 1) {
            projects = fetchedProjects;
          } else {
            projects.addAll(fetchedProjects);
          }
          hasMore = currentPage < totalPages;
          isLoading = false;
          isLoadingMore = false;
        });
      } else {
        setState(() {
          isLoading = false;
          isLoadingMore = false;
          hasMore = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching projects: $e");
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
    }
  }

  Future<void> _loadMoreProjects() async {
    if (!hasMore || isLoadingMore) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final nextPage = currentPage + 1;
      final response = await _auth.callApi(
        method: "GET",
        api: "/project/myproject",
        data: {"page": nextPage.toString()},
        requireAuth: true,
      );

      if (response != null && response["status"] == 1) {
        final data = response["response"]["data"];
        final list = data["list"] as List;
        final newProjects = list
            .map((e) => AllPostingModel.fromJson(e))
            .toList(); // Changed: added .toList()

        // Get updated pagination info
        final totalPage = data["total_page"] ?? 1;
        final apiCurrentPage =
            int.tryParse(data["current_page"].toString()) ?? nextPage;

        setState(() {
          projects.addAll(newProjects);
          currentPage = apiCurrentPage;
          totalPages = totalPage;
          hasMore = currentPage < totalPages;
          isLoadingMore = false;
        });
      } else {
        setState(() {
          isLoadingMore = false;
          hasMore = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading more projects: $e");
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  Future<void> _refreshProjects() async {
    await fetchMyProjects(page: 1);
  }

  // Helper method to calculate time difference
  String _getTimeAgo(String postedDate) {
    try {
      // Parse the posted date - adjust format based on your API response
      // Common formats: "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy", or DateTime string
      DateTime postedDateTime;

      // Try to parse as ISO format first
      try {
        postedDateTime = DateTime.parse(postedDate);
      } catch (e) {
        // If not ISO format, try to parse as dd/MM/yyyy or other formats
        // Split by common separators
        List<String> dateParts;
        if (postedDate.contains('-')) {
          dateParts = postedDate.split('-');
          // Check if format is yyyy-MM-dd
          if (dateParts[0].length == 4) {
            postedDateTime = DateTime(
              int.parse(dateParts[0]),
              int.parse(dateParts[1]),
              int.parse(dateParts[2]),
            );
          } else {
            // Assume dd-MM-yyyy
            postedDateTime = DateTime(
              int.parse(dateParts[2]),
              int.parse(dateParts[1]),
              int.parse(dateParts[0]),
            );
          }
        } else if (postedDate.contains('/')) {
          dateParts = postedDate.split('/');
          // Check if format is dd/MM/yyyy or MM/dd/yyyy
          if (int.parse(dateParts[0]) > 12) {
            // Likely dd/MM/yyyy
            postedDateTime = DateTime(
              int.parse(dateParts[2]),
              int.parse(dateParts[1]),
              int.parse(dateParts[0]),
            );
          } else {
            // Likely MM/dd/yyyy
            postedDateTime = DateTime(
              int.parse(dateParts[2]),
              int.parse(dateParts[0]),
              int.parse(dateParts[1]),
            );
          }
        } else {
          // If all fails, return original string
          return t('posted_on', fallback: "Posted on $postedDate");
        }
      }

      final now = DateTime.now();
      final difference = now.difference(postedDateTime);

      if (difference.inDays > 365) {
        final years = (difference.inDays / 365).floor();
        return t(
          'posted_years_ago',
          fallback: "Posted about $years year${years > 1 ? 's' : ''} ago",
        );
      } else if (difference.inDays > 30) {
        final months = (difference.inDays / 30).floor();
        return t(
          'posted_months_ago',
          fallback: "Posted about $months month${months > 1 ? 's' : ''} ago",
        );
      } else if (difference.inDays > 0) {
        return t(
          'posted_days_ago',
          fallback:
              "Posted about ${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago",
        );
      } else if (difference.inHours > 0) {
        return t(
          'posted_hours_ago',
          fallback:
              "Posted about ${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago",
        );
      } else if (difference.inMinutes > 0) {
        return t(
          'posted_minutes_ago',
          fallback:
              "Posted about ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago",
        );
      } else {
        return t('posted_just_now', fallback: "Posted just now");
      }
    } catch (e) {
      debugPrint("Error parsing date: $e");
      return t('posted_on', fallback: "Posted on $postedDate");
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushAndRemoveUntil(
          context,
          smoothRoute(const BaseNavScreen(initialIndex: 0)),
          (route) => false,
        );
        return false; // ❗ prevent default back
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF6F4F1),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 10, 15, 8),
                child: Row(
                  children: [
                    /// Back
                    GestureDetector(
                      onTap: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          smoothRoute(const BaseNavScreen(initialIndex: 0)),
                          (route) => false,
                        );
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
                      t('my_posted_projects', fallback: "My Posted Projects"),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshProjects,
                  child: isLoading && projects.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.green),
                        )
                      : projects.isEmpty
                      ? Center(
                          child: Text(
                            t(
                              'no_projects_found',
                              fallback: "No projects found",
                            ),
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
                          itemCount: projects.length + (hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= projects.length) {
                              // Loading more indicator
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20,
                                ),
                                child: Center(
                                  child: isLoadingMore
                                      ? const CircularProgressIndicator(
                                          color: Colors.green,
                                        )
                                      : const SizedBox(),
                                ),
                              );
                            }
                            return _projectCard(context, projects[index]);
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String normal, String bold) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: RichText(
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
      ),
    );
  }

  // ---------------- PROJECT CARD ----------------

  Widget _projectCard(BuildContext context, AllPostingModel project) {
    return GestureDetector(
      onTap: () => _openProjectBottomSheet(project),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1F3F5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top Row: Posted Time & Job Type Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: Colors.black26,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _getTimeAgo(project.postedDate),
                      style: const TextStyle(
                        color: Colors.black38,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                _typeBadge(project.type),
              ],
            ),
            const SizedBox(height: 10),

            /// Title
            Text(
              project.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: Color(0xFF111827),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),

            /// Badges: Budget (if present)
            if (project.budget != null &&
                project.budget!.isNotEmpty &&
                project.budget != "null") ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFDBEAFE)),
                ),
                child: Text(
                  "Budget: \$${double.tryParse(project.budget!)?.toStringAsFixed(2) ?? project.budget}",
                  style: const TextStyle(
                    color: Color(0xFF1D4ED8),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            const SizedBox(height: 12),

            /// Stats Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _statItemBadge(
                    icon: Icons.gavel_rounded,
                    label: "${project.bids} ${t('bids', fallback: 'Bids')}",
                    color: const Color(0xFF4B5563),
                    bgColor: const Color(0xFFF3F4F6),
                  ),
                  const SizedBox(width: 8),
                  _statItemBadge(
                    icon: Icons.chat_bubble_outline_rounded,
                    label:
                        "${project.messages} ${t('messages', fallback: 'Messages')}",
                    color: const Color(0xFF2563EB),
                    bgColor: const Color(0xFFEFF6FF),
                  ),
                  const SizedBox(width: 8),
                  _statItemBadge(
                    icon: Icons.check_circle_outline_rounded,
                    label: "${project.hired} ${t('hired', fallback: 'Hired')}",
                    color: const Color(0xFF059669),
                    bgColor: const Color(0xFFECFDF5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItemBadge({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- BOTTOM SHEET ----------------

  void _openProjectBottomSheet(AllPostingModel project) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(height: 20),

              _sheetItem(
                icon: Icons.visibility,
                title: t('view_details', fallback: "View Details"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    smoothRoute(ProjectDetailsEmployer(projectId: project.id)),
                  );
                },
              ),

              _sheetItem(
                icon: Icons.people_alt_rounded,
                title: t('manage_proposal', fallback: "Manage Proposal"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    smoothRoute(
                      ActivityFeedScreen(
                        projectId: project.id,
                        projectTitle: project.title,
                      ),
                    ),
                  );
                },
              ),
              if (project.hired == 0)
                _sheetItem(
                  icon: Icons.edit,
                  title: t('edit_project', fallback: "Edit Project"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      smoothRoute(EditProject(projectId: project.id)),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _sheetItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
    );
  }

  // ---------------- HELPERS ----------------

  Widget _typeBadge(String type) {
    final isFixed = type == "Fixed";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isFixed ? Colors.green.shade100 : Colors.orange.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontSize: 11,
          color: isFixed ? Colors.green : Colors.orange,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
