import 'package:flutter/material.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/freelancer_list/freelancer_card.dart';
import '../../../../core/widgets/freelancer_list/freelancer_filter_bottomsheet.dart';
import '../../data/models/freelancer_model.dart';
import '../../services/freelancer_filter_services.dart';
import '../../services/freelancer_service.dart';

enum SortType { relevance, rating, newest, oldest }

class FreelancerList extends StatefulWidget {
  const FreelancerList({super.key});

  @override
  State<FreelancerList> createState() => _FreelancerListState();
}

class _FreelancerListState extends State<FreelancerList> {

  // ✅ FILTER STATE (PERSISTED)
  List<String> selectedSkills = [];
  String? selectedCountry;
  int? selectedMaxRate;

  bool isLoading = true;
  List<Freelancer> freelancers = [];

  int selectedIndex = 0; // default tab
  final navItems = buildNavItems();
  String selectedSortLabel = "Sort by"; // UI text
  String selectedSortBy = "default";    // API value

  final Map<String, String> sortMap = {
    "Relevance": "relevance",
    "Rating": "rating",
    "Newest": "latest",
    "Oldest": "old",
  };

  void _openFilterSheet() {
    showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.backgroundColor,
      builder: (_) {
        return FreelancerFilterBottomsheet(
          initialSkills: selectedSkills,
          initialCountry: selectedCountry,
          initialMaxRate: selectedMaxRate,
        );
      },
    ).then((result) {
      if (result == null) return;

      setState(() {
        selectedSkills = List<String>.from(result["skills"] ?? []);
        selectedCountry = result["country"];
        selectedMaxRate = result["max_rate"];
        isLoading = true;
      });

      loadFreelancers(
        skills: selectedSkills,
        country: selectedCountry,
        maxRate: selectedMaxRate,
        sortBy: selectedSortBy,
      );

    });
  }

  @override
  void initState() {
    super.initState();
    print ('ddadadd :$FreelancerList');
    loadFreelancers();

  }

  Future<void> loadFreelancers({
    List<String>? skills,
    String? country,
    int? maxRate,
    String? sortBy,
  }) async {
    try {
      final data = await FreelancerService.fetchFreelancers(
        skills: skills,
        country: country,
        maxRate: maxRate ?? 50,
        sortBy: sortBy ?? selectedSortBy,
      );

      setState(() {
        freelancers = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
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
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                        ),
                        height: 42,
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.black54, size: 20),
                            const SizedBox(width: 5),
                            const Expanded(
                              child: TextField(
                                cursorColor: Colors.black45,
                                cursorHeight: 18,
                                decoration: InputDecoration(
                                  hintText: "Search talent",
                                  border: InputBorder.none,
                                  hintStyle: TextStyle(fontSize: 14, color: Colors.black54, height: 1.9),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 4),

                    // ---------------- SORT BY ----------------
                    Theme(
                      data: Theme.of(context).copyWith(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        hoverColor: Colors.transparent,
                      ),
                      child: PopupMenuButton<String>(
                        onSelected: (value) {
                          setState(() {
                            selectedSortLabel = value;
                            selectedSortBy = sortMap[value]!;
                            isLoading = true;
                          });

                          loadFreelancers(
                            skills: selectedSkills,
                            country: selectedCountry,
                            maxRate: selectedMaxRate,
                            sortBy: selectedSortBy,
                          );
                        },

                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: "Relevance",
                            height: 35,
                            child: Text("Relevance"),
                          ),
                          PopupMenuItem(
                            value: "Rating",
                            height: 35,
                            child: Text("Rating"),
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
                          height: 42,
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

                    // ---------------- FILTER ----------------
                    GestureDetector(
                      onTap: _openFilterSheet,
                      child: const Icon(
                        Icons.sort,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                  ],
                ),

              ),

              // ---------------- Freelancer LIST ----------------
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