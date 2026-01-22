import 'dart:convert';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:upwrkz/features/job_post/presentation/pages/job_post_step_three.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/back_continue_button.dart';
import '../../../../core/widgets/buttons/job_post_dropdown_field.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class JobPostStepTwo extends StatefulWidget {
  final String? projectId;
  final String title;
  final String description;

  // 🔑 BACKEND VALUES
  final String categoryId;
  final String subCategoryId;

  // UI ONLY
  final String categoryName;
  final String subCategoryName;

  final String? attachmentOriginalName;

  const JobPostStepTwo({
    super.key,
    this.projectId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.subCategoryId,
    required this.categoryName,
    required this.subCategoryName,
    this.attachmentOriginalName,
  });

  @override
  State<JobPostStepTwo> createState() => _JobPostStepTwoState();
}

class _JobPostStepTwoState extends State<JobPostStepTwo> {

  final AuthUser _authUser = AuthUser();

  bool isLoading = false;

// API-driven lists
  Map<String, dynamic> projectTypeMap = {};
  List<dynamic> skillList = [];

// Selected values
  String? selectedProjectTypeKey;
  List<Map<String, String>> selectedSkills = [];


  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<TextEditingController> questionControllers = [
    TextEditingController(),
  ];

  List<String> get screeningQuestions =>
      questionControllers.map((c) => c.text).where((t) => t.isNotEmpty).toList();
  bool isCoverLetterRequired = false;

  String? selectedProjecttype;

  String? selectedSpeciality;

  final TextEditingController skillsController = TextEditingController();
  // This is your "database" of possible skills to suggest

  List<Map<String, String>> get suggestedSkillsFromApi {
    return skillList
        .where((skill) =>
    !selectedSkills.any(
          (s) => s["skill_id"] == skill["skill_id"],
    ))
        .map<Map<String, String>>((skill) => {
      "skill_id": skill["skill_id"].toString(),
      "skill_name": skill["skill_name"].toString(),
    })
        .toList();
  }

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
        projectTypeMap = data["all_projectType"];
        skillList = data["all_skills"];
      });
    }
  }
  @override
  void dispose() {
    for (final controller in questionControllers) {
      controller.dispose();
    }
    skillsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor, // Light green background
      drawer: const Sidebar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeader(
            onMenuTap: () {
              _scaffoldKey.currentState!.openDrawer(); // <<< OPEN SIDEBAR
            },
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {
              // Open language selection popup
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(15, 20, 15, 20),
                child: Column(
                  children: [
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
                            "2",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(0, 5, 0, 0),
                          child: const Text(
                            "/",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            0,
                            10,
                            0,
                            0,
                          ),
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
                    Center(
                      child: const Text(
                        "Fill the required details",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ),
                    SizedBox(height: 20),

                    OnboardingDropdownField(
                      value: selectedProjectTypeKey != null
                          ? projectTypeMap[selectedProjectTypeKey]["name"]
                          : null,
                      hintText: "Project Type",
                      items: projectTypeMap.values
                          .map<String>((e) => e["name"].toString())
                          .toList(),
                      onChanged: (value) {
                        final key = projectTypeMap.keys.firstWhere(
                              (k) => projectTypeMap[k]["name"] == value,
                        );

                        setState(() {
                          selectedProjectTypeKey = key;
                        });
                      },
                    ),

                    const SizedBox(height: 15),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsetsGeometry.fromSTEB(10, 10, 10, 0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.black12,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // TITLE
                          const Text(
                            "Add screen questions",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // DYNAMIC QUESTION FIELDS
                          Column(
                            children: List.generate(questionControllers.length, (index) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: OnboardingTextField(
                                        controller: questionControllers[index],
                                        label: "Add screen question",
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          questionControllers[index].dispose();
                                          questionControllers.removeAt(index);
                                        });
                                      },
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.redAccent,
                                        size: 22,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),

                          // ADD BUTTON
                          Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  questionControllers.add(TextEditingController());
                                });
                              },
                              child: Container(
                                width: 80,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(40),
                                  border: Border.all(color: AppColors.primary, width: 1.2),
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  "+ Add",
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 0),

                          // CHECKBOX
                          Row(
                            children: [
                              Checkbox(
                                value: isCoverLetterRequired,
                                activeColor: AppColors.primary,
                                onChanged: (value) {
                                  setState(() {
                                    isCoverLetterRequired = value ?? false;
                                  });
                                },
                              ),
                              const Text(
                                "Required cover letter",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.black12,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Add skills here",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 10),
                          // SKILL INPUT WITH SUGGESTIONS

                          TypeAheadField<Map<String, dynamic>>(
                            suggestionsCallback: (pattern) {
                              return skillList
                                  .where((skill) {
                                return skill["skill_name"]
                                    .toLowerCase()
                                    .contains(pattern.toLowerCase()) &&
                                    !selectedSkills.any(
                                          (s) => s["skill_id"] == skill["skill_id"],
                                    );
                              })
                                  .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
                                  .toList();
                            },
                            itemBuilder: (context, suggestion) {
                              return ListTile(title: Text(suggestion["skill_name"]));
                            },
                            onSelected: (skill) {
                              setState(() {
                                selectedSkills.add({
                                  "skill_id": skill["skill_id"],
                                  "skill_name": skill["skill_name"],
                                });
                              });
                            },
                            builder: (context, controller, focusNode) {
                              return TextField(
                                controller: controller,
                                focusNode: focusNode,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  labelText: "Add skills",
                                  floatingLabelBehavior: FloatingLabelBehavior.never,
                                  labelStyle: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: const BorderSide(color: Colors.black12, width: 1),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: const BorderSide(color: Colors.black12, width: 1),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    borderSide: const BorderSide(color: Colors.black12, width: 1),
                                  ),
                                  contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 10),

                          // SELECTED SKILLS
                          if (selectedSkills.isNotEmpty)
                            Wrap(
                              spacing: 8,
                              children: selectedSkills.map((skill) {
                                return InputChip(
                                  label: Text(skill["skill_name"]!),
                                  onDeleted: () {
                                    setState(() {
                                      selectedSkills.remove(skill);
                                    });
                                  },
                                );
                              }).toList(),
                            ),

                          if (selectedSkills.isNotEmpty) const SizedBox(height: 5),

                          // SUGGESTED SKILLS TITLE
                          const Text(
                            "Suggested skills",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),

                          const SizedBox(height: 5),

                          // SUGGESTED SKILLS CHIPS
                          Wrap(
                            spacing: 8,
                            children: suggestedSkillsFromApi.map((skill) {
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedSkills.add(skill);
                                  });
                                },
                                child: Chip(
                                  label: Text(skill["skill_name"]!),
                                  backgroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    side: const BorderSide(color: AppColors.primary),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),

                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BackContinueButton(
        onBack: () {
          Navigator.pop(context);
        },
        onContinue: () {
          if (selectedProjectTypeKey == null || selectedSkills.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Please select project type and skills")),
            );
            return;
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => JobPostStepThree(
                projectId: widget.projectId,
                title: widget.title,
                description: widget.description,

                // 🔑 SEND IDS
                categoryId: widget.categoryId,
                subCategoryId: widget.subCategoryId,

                // UI
                categoryName: widget.categoryName,
                subCategoryName: widget.subCategoryName,

                projectType: selectedProjectTypeKey!,
                skills: selectedSkills,
                screeningQuestions: screeningQuestions,
                coverLetterRequired: isCoverLetterRequired,
                attachmentOriginalName: widget.attachmentOriginalName,
              ),
            ),
          );
        },
      ),
    );
  }

}
