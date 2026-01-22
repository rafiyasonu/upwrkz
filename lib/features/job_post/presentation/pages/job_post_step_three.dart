import 'package:flutter/material.dart';
import 'package:upwrkz/features/job_post/presentation/pages/review_post.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/back_continue_button.dart';
import '../../../../core/widgets/buttons/job_post_dropdown_field.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class JobPostStepThree extends StatefulWidget {
  final String? projectId;
  final String title;
  final String description;

  // 🔑 BACKEND VALUES (REQUIRED)
  final String categoryId;
  final String subCategoryId;

  // UI ONLY (optional)
  final String categoryName;
  final String subCategoryName;

  final String projectType;
  final List<Map<String, String>> skills;
  final List<String> screeningQuestions;
  final bool coverLetterRequired;
  final String? attachmentOriginalName;

  const JobPostStepThree({
    super.key,
    this.projectId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.subCategoryId,
    required this.categoryName,
    required this.subCategoryName,
    required this.projectType,
    required this.skills,
    required this.screeningQuestions,
    required this.coverLetterRequired,
    this.attachmentOriginalName,
  });

  @override
  State<JobPostStepThree> createState() => _JobPostStepThreeState();
}

class _JobPostStepThreeState extends State<JobPostStepThree> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController freelancerController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();
  // Dropdown values
  String? selectedVisibility;
  String? selectedFreelancer;
  String? selectedPaymenttype;
  String? selectedTimerequired;
  String? selectedExperience;
  String? selectedDuration;

  // Dropdown items
  List<String> visibility = ["public", "private", "invite"];
  List<String> freelancer = ["S", "M"];
  List<String> paymenttype = ["hourly", "fixed"];

  final AuthUser _authUser = AuthUser();

  bool isLoading = false;

// API option maps
  List<dynamic> experienceLevels = [];
  Map<String, dynamic> durationMap = {};
  Map<String, dynamic> timeRequiredMap = {};

// Selected KEYS (important for backend)
  String? selectedExperienceKey;
  String? selectedDurationKey;
  String? selectedTimeRequiredKey;

  @override
  void initState() {
    super.initState();
    _loadProjectOptions();
  }
  Future<void> _loadProjectOptions() async {
    setState(() => isLoading = true);

    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/postproject_option",
      requireAuth: true,
    );

    setState(() => isLoading = false);

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"];

      setState(() {
        experienceLevels = data["all_projectExperienceLevel"];
        durationMap = data["all_projectDuration"];
        timeRequiredMap = data["all_projectDurationTime"];
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to load options")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeader(
            onMenuTap: () => _scaffoldKey.currentState!.openDrawer(),
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {},
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Step Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            "3",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Padding(
                          padding: EdgeInsets.only(top: 5),
                          child: Text(
                            "/",
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              "4",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Center(
                      child: Text(
                        "Visibility & Budget",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ),

                    const SizedBox(height: 20),

                    OnboardingDropdownField(
                      value: selectedVisibility,
                      hintText: "Who can see your project",
                      items: visibility,
                      onChanged: (value) {
                        setState(() {
                          selectedVisibility = value!;
                        });
                      },
                    ),

                    const SizedBox(height: 15),

                    OnboardingDropdownField(
                      value: selectedFreelancer,
                      hintText: "No. of freelancer required",
                      items: freelancer,
                      onChanged: (value) {
                        setState(() {
                          selectedFreelancer = value!;
                          // Clear count when not needed
                          if (selectedFreelancer != "More than one freelancer") {
                            freelancerController.clear();
                          }
                        });
                      },
                    ),

                    if (selectedFreelancer == "M") ...[
                      const SizedBox(height: 15),
                      OnboardingTextField(
                        controller: freelancerController,
                        label: "Enter no. of freelancer",
                      ),
                    ],

                    const SizedBox(height: 15),

                    OnboardingDropdownField(
                      value: selectedPaymenttype,
                      hintText: "Payment type",
                      items: paymenttype,
                      onChanged: (value) {
                        setState(() {
                          selectedPaymenttype = value!;

                          if (selectedPaymenttype == "Hourly") {
                            budgetController.clear();
                          } else if (selectedPaymenttype == "Fixed") {
                            selectedDuration = null;
                            selectedTimerequired = null;
                          }
                        });
                      },
                    ),

                    // EXPERIENCE (common for both)
                    if (selectedPaymenttype != null) ...[
                      const SizedBox(height: 15),
                      OnboardingDropdownField(
                        value: selectedExperienceKey != null
                            ? experienceLevels.firstWhere(
                                (e) => e["experience_level_key"] == selectedExperienceKey
                        )["experience_level_name"]
                            : null,
                        hintText: "Experience",
                        items: experienceLevels
                            .map<String>((e) => e["experience_level_name"].toString())
                            .toList(),
                        onChanged: (value) {
                          final item = experienceLevels.firstWhere(
                                (e) => e["experience_level_name"] == value,
                          );

                          setState(() {
                            selectedExperienceKey = item["experience_level_key"];
                          });
                        },
                      ),
                    ],

// HOURLY FLOW
                    if (selectedPaymenttype == "hourly") ...[
                      const SizedBox(height: 15),
                      OnboardingDropdownField(
                        value: selectedDurationKey != null
                            ? durationMap[selectedDurationKey]["name"]
                            : null,
                        hintText: "Duration",
                        items: durationMap.values
                            .map<String>((e) => e["name"].toString())
                            .toList(),
                        onChanged: (value) {
                          final key = durationMap.keys.firstWhere(
                                (k) => durationMap[k]["name"] == value,
                          );

                          setState(() {
                            selectedDurationKey = key;
                          });
                          print("duration: $selectedDurationKey");
                        },
                      ),

                      const SizedBox(height: 15),
                      OnboardingDropdownField(
                        value: selectedTimeRequiredKey != null
                            ? timeRequiredMap[selectedTimeRequiredKey]["freelanceName"]
                            : null,
                        hintText: "Time required",
                        items: timeRequiredMap.values
                            .map<String>((e) => e["freelanceName"].toString())
                            .toList(),
                        onChanged: (value) {
                          final key = timeRequiredMap.keys.firstWhere(
                                (k) => timeRequiredMap[k]["freelanceName"] == value,
                          );

                          setState(() {
                            selectedTimeRequiredKey = key;
                          });
                        },
                      ),
                    ],

// FIXED FLOW
                    if (selectedPaymenttype == "fixed") ...[
                      const SizedBox(height: 15),
                      OnboardingTextField(
                        controller: budgetController,
                        label: "Enter your fixed budget",
                      ),
                    ],

                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: BackContinueButton(
        onBack: () => Navigator.pop(context),
        onContinue: () {
          // COMMON REQUIRED
          if (selectedVisibility == null ||
              selectedFreelancer == null ||
              selectedPaymenttype == null ||
              selectedExperienceKey == null) {
            _showError("Please fill all required fields");
            return;
          }

          // Freelancer count only if multiple
          if (selectedFreelancer == "M" &&
              freelancerController.text.trim().isEmpty) {
            _showError("Please enter number of freelancers");
            return;
          }

          // HOURLY VALIDATION
          if (selectedPaymenttype == "hourly") {
            if (selectedDurationKey == null ||
                selectedTimeRequiredKey == null) {
              _showError("Please fill duration and time required");
              return;
            }
          }

          // FIXED VALIDATION
          if (selectedPaymenttype == "fixed") {
            if (budgetController.text.trim().isEmpty) {
              _showError("Please enter your budget");
              return;
            }
          }

          // ✅ ALL VALID — PROCEED
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReviewPost(
                // STEP 1
                title: widget.title,
                description: widget.description,

                // 🔑 PASS IDS
                categoryId: widget.categoryId,
                subCategoryId: widget.subCategoryId,

                // UI
                categoryName: widget.categoryName,
                subCategoryName: widget.subCategoryName,

                // STEP 2
                projectType: widget.projectType,
                skills: widget.skills,
                screeningQuestions: widget.screeningQuestions,
                coverLetterRequired: widget.coverLetterRequired,
                attachmentOriginalName: widget.attachmentOriginalName,

                // STEP 3
                visibility: selectedVisibility!,
                freelancerType: selectedFreelancer!,
                freelancerCount: freelancerController.text,
                paymentType: selectedPaymenttype!,
                experienceLevelKey: selectedExperienceKey!,
                durationKey: selectedDurationKey,
                timeRequiredKey: selectedTimeRequiredKey,
                budget: budgetController.text,
              ),
            ),
          );
        },
      ),
    );
  }
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

}
