import 'package:flutter/material.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/freelancer_list/freelancer_card.dart';
import '../../../../core/widgets/freelancer_list/freelancer_filter_bottomsheet.dart';
import '../../data/models/freelancer_model.dart';
import '../../services/freelancer_filter_services.dart';
import '../../services/freelancer_service.dart';

class FreelancerList extends StatefulWidget {
  const FreelancerList({super.key});

  @override
  State<FreelancerList> createState() => _JobListState();
}

class _JobListState extends State<FreelancerList> {
  int selectedIndex = 0; // default tab
  final navItems = buildNavItems();

  void _openFilterSheet() async {
    final filters = await FreelancerFilterServices.fetchFilters();
    if (filters == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return FreelancerFilterBottomsheet(filters: filters);
      },
    );
  }

  bool isLoading = true;
  List<Freelancer> freelancers = [];

  @override
  void initState() {
    super.initState();
    loadFreelancers();
  }

  Future<void> loadFreelancers() async {
    try {
      final data = await FreelancerService.fetchFreelancers();
      setState(() {
        freelancers = data;
        isLoading = false;
      });
    } catch (e) {
      isLoading = false;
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
                  Image.asset("assets/images/logo.png", height: 35),
                  GestureDetector(
                    child: const Icon(
                      Icons.notifications,
                      size: 25,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),

              // ---------------- SEARCH BAR ----------------
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 6, 0, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        height: 46,
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsetsGeometry.fromSTEB(
                                0,
                                3,
                                0,
                                0,
                              ),
                              child: const Icon(
                                Icons.search,
                                color: Colors.black54,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: "Search jobs",
                                  border: InputBorder.none,
                                  hintStyle: TextStyle(
                                    fontSize: 15,
                                    color: Colors.black54,
                                  ),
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
                    : freelancers.isEmpty
                    ? const Center(child: Text("No freelancers found"))
                    : ListView.builder(
                        itemCount: freelancers.length,
                        itemBuilder: (context, index) {
                          return FreelancerCard(freelancer: freelancers[index]);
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
