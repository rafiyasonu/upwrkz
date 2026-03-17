import 'package:flutter/material.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/features/dashboard/presentation/pages/activity_feed_screen.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../edit_project/edit_project.dart';
import '../../../job_list/presentation/pages/project_details_employer.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/all_posting_model.dart';

class AllPosting extends StatefulWidget {
  const AllPosting({Key? key}) : super(key: key);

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
        data: {
          "page": page.toString(),
        },
        requireAuth: true,
      );

      if (response != null && response["status"] == 1) {
        final data = response["response"]["data"];
        final list = data["list"] as List;
        final fetchedProjects = list.map((e) => AllPostingModel.fromJson(e)).toList();
        
        // Get pagination info from API response
        final totalPage = data["total_page"] ?? 1;
        final apiCurrentPage = int.tryParse(data["current_page"].toString()) ?? 1;
        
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
        data: {
          "page": nextPage.toString(),
        },
        requireAuth: true,
      );

      if (response != null && response["status"] == 1) {
        final data = response["response"]["data"];
        final list = data["list"] as List;
        final newProjects = list.map((e) => AllPostingModel.fromJson(e)).toList();
        
        // Get updated pagination info
        final totalPage = data["total_page"] ?? 1;
        final apiCurrentPage = int.tryParse(data["current_page"].toString()) ?? nextPage;
        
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1),
      drawer: const Sidebar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 25, 15, 25),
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
                const Text(
                  "My Posted Projects",
                  style: TextStyle(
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
                      MaterialPageRoute(
                        builder: (context) => const NotificationScreen(),
                      ),
                    );
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 40,
                        width: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF1F5F1A),
                        ),
                        child: const Icon(
                          Icons.notifications_none,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          height: 14,
                          width: 14,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7ED321),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshProjects,
              child: isLoading && projects.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : projects.isEmpty
                      ? const Center(
                          child: Text(
                            "No projects found",
                            style: TextStyle(fontSize: 16, color: Colors.grey),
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
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                child: Center(
                                  child: isLoadingMore
                                      ? const CircularProgressIndicator()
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
      child: Card(
        margin: const EdgeInsets.only(bottom: 15),
        elevation: 0.25,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Title + Type
              Row(
                children: [
                  Expanded(
                    child: Text(
                      project.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _typeBadge(project.type),
                ],
              ),

              const SizedBox(height: 6),

              /// Posted Date
              Row(
                children: [
                  const Icon(Icons.schedule,
                      size: 14, color: Colors.black54),
                  const SizedBox(width: 4),
                  Text(
                    "Posted on ${project.postedDate}",
                    style: const TextStyle(
                        fontSize: 12, color: Colors.black45),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              /// Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _statItem("Bids", project.bids),
                      const SizedBox(width: 30),
                      _statItem("Messages", project.messages),
                      const SizedBox(width: 30),
                      _statItem("Hired", project.hired),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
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
                title: "View Details",
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProjectDetailsEmployer(
                        projectId: project.id
                      ),
                    ),
                  );
                },
              ),

              _sheetItem(
                icon: Icons.people_alt_rounded,
                title: "Manage Proposal",
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ActivityFeedScreen(
                        projectId: project.id,
                      ),
                    ),
                  );
                },
              ),
              if (project.hired == 0)

                _sheetItem(
                icon: Icons.edit,
                title: "Edit Project",
                onTap: () {
                  Navigator.pop(context);
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (_) => JobPostStepOne(
                  //       projectId: project.id, // 🔥 THIS IS dataid
                  //     ),
                  //   ),
                  // );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProject(
                        projectId: project.id, // 🔥 THIS IS dataid
                      ),
                    ),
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
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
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

  Widget _statItem(String label, int value) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}
