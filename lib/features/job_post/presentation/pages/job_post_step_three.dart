import 'package:flutter/material.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/buttons/full_width_button.dart';
import 'package:upwrkz/features/job_post/presentation/pages/review_post.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';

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
  Map<String, String> freelancerMap = {
    t('one_freelancer', fallback: "One freelancer"): "S",
    t('more_than_one_freelancer', fallback: "More than one freelancer"): "M",
  };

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
  String? selectedExperienceId; // numeric ID for backend (e.g. "1", "2", "3")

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
        SnackBar(
          content: Text(
            t('failed_to_load_options', fallback: "Failed to load options"),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1),

      body: SafeArea(
        child: Column(
          children: [
            /// TOP BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 0),
                  Text(
                    t('visibility_budget', fallback: "Visibility & budget"),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            /// STEP INDICATOR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      /// 03 CIRCLE
                      Container(
                        height: 28,
                        width: 28,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4C9C2F),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Padding(
                            padding: EdgeInsets.all(2),
                            child: Text(
                              "03",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      const Text(
                        "/",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4C9C2F),
                        ),
                      ),

                      const SizedBox(width: 8),

                      /// 04 CIRCLE
                      Container(
                        height: 28,
                        width: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Color(0xFF4C9C2F),
                            width: 1.5,
                          ),
                        ),
                        child: const Center(
                          child: Padding(
                            padding: EdgeInsets.all(2),
                            child: Text(
                              "04",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF4C9C2F),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  /// PROGRESS BAR
                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: SizedBox(
                      height: 5,
                      child: Stack(
                        children: [
                          /// Background
                          Container(
                            width: double.infinity,
                            color: Colors.grey.shade300,
                          ),

                          /// Gradient Progress
                          FractionallySizedBox(
                            widthFactor: 0.75, // progress value
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF255812),
                                    Color(0xFF4FBE27),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 35),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    children: [
                      OnboardingDropdownField(
                        value: selectedVisibility != null
                            ? selectedVisibility![0].toUpperCase() +
                                  selectedVisibility!.substring(1)
                            : null,
                        hintText: t(
                          'who_can_see_project',
                          fallback: "Who can see your project *",
                        ),
                        items: const ["Public", "Private", "Invite"],
                        onChanged: (value) {
                          setState(() {
                            selectedVisibility = value!.toLowerCase();
                          });
                        },
                      ),

                      const SizedBox(height: 15),

                      OnboardingDropdownField(
                        value: selectedFreelancer != null
                            ? freelancerMap.entries
                                  .firstWhere(
                                    (e) => e.value == selectedFreelancer,
                                  )
                                  .key
                            : null,
                        hintText: t(
                          'no_of_freelancer_required',
                          fallback: "No. of freelancer required *",
                        ), // Added asterisk
                        items: freelancerMap.keys.toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedFreelancer = freelancerMap[value];

                            // Clear count when not needed
                            if (selectedFreelancer != "M") {
                              freelancerController.clear();
                            }
                          });
                        },
                      ),

                      if (selectedFreelancer == "M") ...[
                        const SizedBox(height: 15),
                        OnboardingTextField(
                          controller: freelancerController,
                          label: t(
                            'enter_no_of_freelancer',
                            fallback: "Enter no. of freelancer *",
                          ), // Added asterisk
                          keyboardType: TextInputType.number,
                        ),
                      ],

                      const SizedBox(height: 15),

                      OnboardingDropdownField(
                        value: selectedPaymenttype != null
                            ? selectedPaymenttype![0].toUpperCase() +
                                  selectedPaymenttype!.substring(1)
                            : null,
                        hintText: t('payment_type', fallback: "Payment type *"),
                        items: const ["Hourly", "Fixed"],
                        onChanged: (value) {
                          setState(() {
                            selectedPaymenttype = value!.toLowerCase();

                            if (selectedPaymenttype == "hourly") {
                              budgetController.clear();
                            } else if (selectedPaymenttype == "fixed") {
                              selectedDurationKey = null;
                              selectedTimeRequiredKey = null;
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
                                  (e) =>
                                      e["experience_level_key"] ==
                                      selectedExperienceKey,
                                )["experience_level_name"]
                              : null,
                          hintText: t(
                            'experiencee',
                            fallback: "Experience *",
                          ), // Added asterisk
                          items: experienceLevels
                              .map<String>(
                                (e) => e["experience_level_name"].toString(),
                              )
                              .toList(),
                          onChanged: (value) {
                            final item = experienceLevels.firstWhere(
                              (e) => e["experience_level_name"] == value,
                            );

                            setState(() {
                              selectedExperienceKey =
                                  item["experience_level_key"];
                              selectedExperienceId = item["experience_level_id"]
                                  .toString();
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
                          hintText: t(
                            'duration',
                            fallback: "Duration *",
                          ), // Added asterisk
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
                          hintText: t(
                            'time_required',
                            fallback: "Time required *",
                          ), // Added asterisk
                          items: timeRequiredMap.values
                              .map<String>((e) => e["freelanceName"].toString())
                              .toList(),
                          onChanged: (value) {
                            final key = timeRequiredMap.keys.firstWhere(
                              (k) =>
                                  timeRequiredMap[k]["freelanceName"] == value,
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
                          label: t(
                            'enter_fixed_budget',
                            fallback: "Enter your fixed budget *",
                          ), // Added asterisk
                          keyboardType: TextInputType.number,
                        ),
                      ],

                      const SizedBox(height: 40),

                      FullWidthButton(
                        title: t('continue', fallback: "Continue"),
                        isLoading: isLoading,
                        onTap: () {
                          // COMMON REQUIRED
                          if (selectedVisibility == null ||
                              selectedFreelancer == null ||
                              selectedPaymenttype == null ||
                              selectedExperienceKey == null) {
                            _showError(
                              t(
                                'fill_all_required_fields',
                                fallback: "Please fill all required fields",
                              ),
                            );
                            return;
                          }

                          // Freelancer count only if multiple
                          if (selectedFreelancer == "M" &&
                              freelancerController.text.trim().isEmpty) {
                            _showError(
                              t(
                                'enter_number_of_freelancers',
                                fallback: "Please enter number of freelancers",
                              ),
                            );
                            return;
                          }

                          // HOURLY VALIDATION
                          if (selectedPaymenttype == "hourly") {
                            if (selectedDurationKey == null ||
                                selectedTimeRequiredKey == null) {
                              _showError(
                                t(
                                  'fill_duration_time_required',
                                  fallback:
                                      "Please fill duration and time required",
                                ),
                              );
                              return;
                            }
                          }

                          // FIXED VALIDATION
                          if (selectedPaymenttype == "fixed") {
                            if (budgetController.text.trim().isEmpty) {
                              _showError(
                                t(
                                  'please_enter_budget',
                                  fallback: "Please enter your budget",
                                ),
                              );
                              return;
                            }
                          }

                          // Dismiss keyboard
                          FocusScope.of(context).unfocus();

                          /// PRINT DATA IN CONSOLE
                          debugPrint(
                            "========= JOB POST STEP 3 DATA =========",
                          );

                          // Data from Step 1 & 2
                          debugPrint("Title: ${widget.title}");
                          debugPrint("Description: ${widget.description}");
                          debugPrint("Category ID: ${widget.categoryId}");
                          debugPrint(
                            "Sub Category ID: ${widget.subCategoryId}",
                          );
                          debugPrint("Category Name: ${widget.categoryName}");
                          debugPrint(
                            "Sub Category Name: ${widget.subCategoryName}",
                          );
                          debugPrint("Project Type: ${widget.projectType}");
                          debugPrint("Selected Skills: ${widget.skills}");
                          debugPrint(
                            "Screening Questions: ${widget.screeningQuestions}",
                          );
                          debugPrint(
                            "Cover Letter Required: ${widget.coverLetterRequired}",
                          );
                          debugPrint(
                            "Attachment Name: ${widget.attachmentOriginalName}",
                          );

                          // Data from Step 3
                          debugPrint("Visibility: $selectedVisibility");
                          debugPrint("Freelancer Type: $selectedFreelancer");
                          debugPrint(
                            "Freelancer Count: ${freelancerController.text}",
                          );
                          debugPrint("Payment Type: $selectedPaymenttype");
                          debugPrint(
                            "Experience Level Key: $selectedExperienceKey",
                          );
                          debugPrint(
                            "Duration Key: ${selectedPaymenttype == "hourly" ? selectedDurationKey : null}",
                          );
                          debugPrint(
                            "Time Required Key: ${selectedPaymenttype == "hourly" ? selectedTimeRequiredKey : null}",
                          );
                          debugPrint(
                            "Budget: ${selectedPaymenttype == "fixed" ? budgetController.text : ""}",
                          );

                          debugPrint("=======================================");

                          // ✅ NAVIGATE
                          Navigator.push(
                            context,
                            smoothRoute(
                              ReviewPost(
                                // STEP 1
                                title: widget.title,
                                description: widget.description,

                                categoryId: widget.categoryId,
                                subCategoryId: widget.subCategoryId,

                                categoryName: widget.categoryName,
                                subCategoryName: widget.subCategoryName,

                                // STEP 2
                                projectType: widget.projectType,
                                skills: widget.skills,
                                screeningQuestions: widget.screeningQuestions,
                                coverLetterRequired: widget.coverLetterRequired,
                                attachmentOriginalName:
                                    widget.attachmentOriginalName,

                                // STEP 3
                                visibility: selectedVisibility!,
                                freelancerType: selectedFreelancer!,
                                freelancerCount: freelancerController.text,
                                paymentType: selectedPaymenttype!,
                                experienceLevelKey:
                                    selectedExperienceId ??
                                    selectedExperienceKey!,
                                durationKey: selectedPaymenttype == "hourly"
                                    ? selectedDurationKey
                                    : null,
                                timeRequiredKey: selectedPaymenttype == "hourly"
                                    ? selectedTimeRequiredKey
                                    : null,
                                budget: selectedPaymenttype == "fixed"
                                    ? budgetController.text
                                    : "",
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
