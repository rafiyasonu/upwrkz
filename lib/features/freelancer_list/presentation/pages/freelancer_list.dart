import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/freelancer_list/freelancer_card.dart';
import '../../../../core/widgets/freelancer_list/freelancer_filter_bottomsheet.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/freelancer_model.dart';
import '../../services/freelancer_service.dart';

enum SortType { relevance, rating, newest, oldest }

class FreelancerList extends StatefulWidget {
  const FreelancerList({super.key});

  @override
  State<FreelancerList> createState() => _FreelancerListState();
}

class _FreelancerListState extends State<FreelancerList> {
  final TextEditingController searchController = TextEditingController();
  Timer? _debounce;
  String? searchTerm;
  // ✅ FILTER STATE (PERSISTED)
  List<String> selectedSkills = [];
  String? selectedCountry;
  int? selectedMaxRate;

  bool isLoading = true;
  List<Freelancer> freelancers = [];

  String selectedSortLabel = t('relevance', fallback: "Relevance");
  String? selectedSortBy; // ✅ null means relevance

  final Map<String, String?> sortMap = {
    t('relevance', fallback: "Relevance"): null, // ✅ default behavior
    t('rating', fallback: "Rating"): "rating",
    t('newest', fallback: "Newest"): "latest",
    t('oldest', fallback: "Oldest"): "old",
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
        term: searchTerm,
      );
    });
  }

  @override
  void initState() {
    super.initState();

    // ✅ Explicitly reset everything
    selectedSkills = [];
    selectedCountry = null;
    selectedMaxRate = null;
    selectedSortBy = null;
    selectedSortLabel = t('relevance', fallback: "Relevance");

    loadFreelancers(); // 🔥 pure API call
  }

  Future<void> loadFreelancers({
    List<String>? skills,
    String? country,
    int? maxRate,
    String? sortBy,
    String? term,
  }) async {
    try {
      final data = await FreelancerService.fetchFreelancers(
        skills: skills,
        country: country,
        maxRate: maxRate ?? 50,
        sortBy: sortBy, // null = relevance
        term: term,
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
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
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
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
            child: Column(
              children: [
                // ---------------- HEADER with Back and Title ----------------
                Row(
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
                      t('freelancers', fallback: "Freelancers"),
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
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // ---------------- SEARCH FIELD ----------------
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 22),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 15),
                        const Icon(Icons.search, color: Colors.grey, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            decoration: InputDecoration(
                              hintText: t(
                                'find_talent',
                                fallback: "Find talent...",
                              ),
                              hintStyle: const TextStyle(
                                color: Colors.grey,
                                fontSize: 15,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (value) {
                              if (_debounce?.isActive ?? false)
                                _debounce!.cancel();

                              _debounce = Timer(
                                const Duration(milliseconds: 500),
                                () {
                                  setState(() {
                                    searchTerm = value.trim();
                                    isLoading = true;
                                  });

                                  loadFreelancers(
                                    skills: selectedSkills,
                                    country: selectedCountry,
                                    maxRate: selectedMaxRate,
                                    sortBy: selectedSortBy,
                                    term: searchTerm,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ---------------- Freelancer LIST ----------------
                Expanded(
                  child: isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
                      : freelancers.isEmpty
                      ? Center(
                          child: Text(
                            t(
                              'no_freelancers_found',
                              fallback: "No freelancers found",
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: freelancers.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 0),
                              child: FreelancerCard(
                                freelancer: freelancers[index],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(15, 0, 15, 0),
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
                                      margin: const EdgeInsets.only(bottom: 20),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE5E7EB),
                                        borderRadius: BorderRadius.circular(10),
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

                                          /// Rating
                                          RadioListTile<String>(
                                            value: t(
                                              'rating',
                                              fallback: "Rating",
                                            ),
                                            groupValue: tempSort,
                                            activeColor: AppColors.primary,
                                            title: Text(
                                              t('rating', fallback: "Rating"),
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
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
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

                          if (value == t('relevance', fallback: "Relevance")) {
                            selectedSortBy = null;
                          } else if (value == t('rating', fallback: "Rating")) {
                            selectedSortBy = "rating";
                          } else if (value == t('newest', fallback: "Newest")) {
                            selectedSortBy = "latest";
                          } else if (value == t('oldest', fallback: "Oldest")) {
                            selectedSortBy = "old";
                          }

                          isLoading = true;
                        });

                        loadFreelancers(
                          skills: selectedSkills,
                          country: selectedCountry,
                          maxRate: selectedMaxRate,
                          sortBy: selectedSortBy,
                          term: searchTerm,
                        );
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
        ),
      ),
    );
  }
}
