import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/freelancer_list/presentation/pages/hire_freelancer.dart';
import '../../../features/project_screens_employer/data/models/all_posting_model.dart';
import '../../routes/smooth_route.dart';

class HireFreelancerDialog extends StatefulWidget {
  final String memberId;
  final String memberName;
  final String memberHeading;
  final String logo;

  const HireFreelancerDialog({
    super.key,
    required this.memberId,
    required this.memberName,
    required this.memberHeading,
    required this.logo,
  });

  @override
  State<HireFreelancerDialog> createState() => _HireFreelancerDialogState();
}

class _HireFreelancerDialogState extends State<HireFreelancerDialog> {
  AllPostingModel? selectedProject;
  bool isLoading = false;
  bool isLoadingMore = false;
  List<AllPostingModel> projects = [];

  int currentPage = 1;
  int totalPages = 1;
  bool hasMorePages = true;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchFirstPage();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// FETCH FIRST PAGE ONLY
  Future<void> _fetchFirstPage() async {
    setState(() {
      isLoading = true;
      projects.clear();
      currentPage = 1;
      hasMorePages = true;
    });

    final authUser = AuthUser();

    final response = await authUser.callApi(
      method: "GET",
      api: "/project/myproject",
      extraQuery: {"project_status": 2, "page": currentPage},
    );

    if (response != null && response["status"] == 1) {
      final data = response["response"]?["data"];
      final list = data?["list"] as List<dynamic>?;

      if (list != null && list.isNotEmpty) {
        projects.addAll(list.map((e) => AllPostingModel.fromJson(e)).toList());
      }

      totalPages = data?["total_page"] ?? 1;
      hasMorePages = currentPage < totalPages;

      // Auto-select first project if available
      if (projects.isNotEmpty && selectedProject == null) {
        selectedProject = projects.first;
      }
    }

    setState(() => isLoading = false);
  }

  /// LOAD NEXT PAGE
  Future<void> _loadNextPage() async {
    if (isLoadingMore || !hasMorePages) return;

    setState(() => isLoadingMore = true);

    final authUser = AuthUser();
    currentPage++;

    final response = await authUser.callApi(
      method: "GET",
      api: "/project/myproject",
      extraQuery: {"project_status": 2, "page": currentPage},
    );

    if (response != null && response["status"] == 1) {
      final data = response["response"]?["data"];
      final list = data?["list"] as List<dynamic>?;

      if (list != null && list.isNotEmpty) {
        setState(() {
          projects.addAll(
            list.map((e) => AllPostingModel.fromJson(e)).toList(),
          );
        });
      }

      totalPages = data?["total_page"] ?? 1;
      hasMorePages = currentPage < totalPages;
    } else {
      hasMorePages = false;
    }

    setState(() => isLoadingMore = false);
  }

  /// SCROLL LISTENER FOR PAGINATION
  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 100 &&
        !isLoadingMore &&
        hasMorePages) {
      _loadNextPage();
    }
  }

  /// PROCESS HIRE
  void _processHire() async {
    if (selectedProject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a project'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context);

    final result = await Navigator.push(
      context,
      smoothRoute(
        HireFreelancer(
          projectId: selectedProject!.id,
          projectTitle: selectedProject!.title,
          bidId: widget.memberId,
          memberId: widget.memberId,
          memberName: widget.memberName, // ✅ NEW
          memberHeading: widget.memberHeading, // ✅ NEW
          logo: widget.logo,
        ),
      ),
    );

    if (result != null) {
      debugPrint("Offer submitted for project id: $result");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Hire Freelancer',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  )
                : Column(
                    children: [
                      const Divider(height: 1),

                      // Project List Title
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'All Projects',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ),
                      ),

                      // Project List with Pagination
                      Expanded(
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: projects.length + (hasMorePages ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == projects.length) {
                              // Loading indicator at bottom
                              return Padding(
                                padding: const EdgeInsets.all(16),
                                child: Center(
                                  child: isLoadingMore
                                      ? const SizedBox(
                                          height: 24,
                                          width: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.green,
                                          ),
                                        )
                                      : hasMorePages
                                      ? const Text(
                                          'Scroll to load more...',
                                          style: TextStyle(color: Colors.grey),
                                        )
                                      : const Text(
                                          'No more projects',
                                          style: TextStyle(color: Colors.grey),
                                        ),
                                ),
                              );
                            }

                            final project = projects[index];
                            final isSelected =
                                selectedProject?.id == project.id;

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedProject = project;
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary.withOpacity(0.1)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : Colors.grey.shade200,
                                    width: isSelected ? 1 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        project.title ?? '',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle,
                                        color: AppColors.primary,
                                        size: 24,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Process Button
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _processHire,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Process',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// OPEN PROJECT SELECTOR BOTTOM SHEET
  void _openProjectSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Project',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            // Project List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: projects.length,
                itemBuilder: (context, index) {
                  final project = projects[index];
                  final isSelected = selectedProject?.id == project.id;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedProject = project;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withOpacity(0.1)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              project.title ?? '',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.primary,
                              size: 24,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
