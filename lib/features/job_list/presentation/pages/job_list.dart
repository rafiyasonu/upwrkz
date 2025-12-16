import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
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

class _JobListState extends State<JobList>
    with SingleTickerProviderStateMixin {

  int selectedIndex = 0; // default tab
  final navItems = buildNavItems();

  List<JobModel> jobs = [];
  bool isLoading = true;
  int page = 1;

  @override
  void initState() {
    super.initState();
    fetchJobList();
  }

  Future<void> fetchJobList() async {
    try {
      final data = await JobService.fetchJobs(page: page);
      setState(() {
        jobs = data;
        isLoading = false;
      });
    } catch (e) {
      isLoading = false;
      debugPrint("❌ Job API Error: $e");
    }
  }

  void _openFilterSheet() async {
    final filters = await JobFilterService.fetchFilters();
    if (filters == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return FilterBottomSheet(filters: filters);
      },
    );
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
                  Image.asset(
                    "assets/images/logo.png",
                    height: 40,
                  ),
                  GestureDetector(
                    child: const Icon(
                      Icons.notifications,
                      size: 28,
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
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        height: 50,
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.black54),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: "Search jobs",
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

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
                    ? const Center(child: CircularProgressIndicator())
                    : jobs.isEmpty
                    ? const Center(child: Text("No jobs found"))
                    : ListView.separated(
                  itemCount: jobs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 0),
                  itemBuilder: (context, index) {
                    return JobCard(job: jobs[index]);
                  },
                ),
              ),

            ],
          ),
        ),
      ),

      // ---------------- BOTTOM NAVIGATION ----------------
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) {
          setState(() => selectedIndex = index);
        },
      ),
    );
  }

}
