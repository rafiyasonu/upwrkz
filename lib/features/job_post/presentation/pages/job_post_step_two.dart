import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/buttons/full_width_button.dart';
import 'package:upwrkz/features/job_post/presentation/pages/job_post_step_three.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';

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
  List<TextEditingController> questionControllers = [];

  List<String> get screeningQuestions => questionControllers
      .map((c) => c.text)
      .where((t) => t.isNotEmpty)
      .toList();
  bool isCoverLetterRequired = false;

  String? selectedProjecttype;

  String? selectedSpeciality;

  final TextEditingController skillsController = TextEditingController();
  // This is your "database" of possible skills to suggest

  final TextEditingController questionInputController = TextEditingController();
  bool showQuestionField = false;

  bool showAllSelectedSkills = false;
  bool showAllSuggestedSkills = false;

  List<Map<String, String>> get suggestedSkillsFromApi {
    return skillList
        .where(
          (skill) =>
      !selectedSkills.any((s) => s["skill_id"] == skill["skill_id"]),
    )
        .map<Map<String, String>>(
          (skill) => {
        "skill_id": skill["skill_id"].toString(),
        "skill_name": skill["skill_name"].toString(),
      },
    )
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
    questionInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1), // Light green background
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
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
                    t('project_details', fallback: "Project Details"),
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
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
                      /// 01 CIRCLE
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
                              "02",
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
                            widthFactor: 0.50, // progress value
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
                        value: selectedProjectTypeKey != null
                            ? projectTypeMap[selectedProjectTypeKey]["name"]
                            : null,
                        hintText: t('project_type', fallback: "Project Type"),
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

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// INPUT FIELD
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 12),

                                const Icon(
                                  Icons.add,
                                  size: 20,
                                  color: Colors.black54,
                                ),

                                const SizedBox(width: 10),

                                /// TEXT FIELD
                                Expanded(
                                  child: TextField(
                                    controller: questionInputController,
                                    onChanged: (value) => setState(() {}),
                                    scrollPadding: const EdgeInsets.only(bottom: 200),
                                    cursorHeight: 18,
                                    cursorColor: Colors.grey,
                                    decoration: InputDecoration(
                                      hintText: t('add_screen_question_optional', fallback: "Add Screen Question (Optional)"),
                                      hintStyle: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),

                                /// DONE BUTTON
                                GestureDetector(
                                  onTap: () {
                                    if (questionInputController.text
                                        .trim()
                                        .isEmpty) {
                                      return;
                                    }

                                    setState(() {
                                      questionControllers.add(
                                        TextEditingController(
                                          text: questionInputController.text
                                              .trim(),
                                        ),
                                      );

                                      questionInputController.clear();
                                      FocusScope.of(context).unfocus();
                                    });
                                  },
                                  child: Opacity(
                                    opacity: questionInputController.text.trim().isEmpty ? 0.5 : 1.0,
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                        color: questionInputController.text.trim().isEmpty
                                            ? Colors.grey
                                            : AppColors.primary,
                                      ),
                                      child: const Icon(
                                        Icons.check,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          /// QUESTION LIST
                          Column(
                            children: List.generate(
                              questionControllers.length,
                                  (index) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 13,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          questionControllers[index].text,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            questionControllers[index]
                                                .dispose();
                                            questionControllers.removeAt(index);
                                          });
                                        },
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.green,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),

                          /// REQUIRED COVER LETTER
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
                              Text(
                                t('required_cover_letter', fallback: "Required cover letter"),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// ADD SKILLS FIELD
                          TypeAheadField<Map<String, dynamic>>(
                            controller: skillsController,
                            suggestionsCallback: (pattern) {
                              return skillList
                                  .where((skill) {
                                return skill["skill_name"]
                                    .toLowerCase()
                                    .contains(pattern.toLowerCase()) &&
                                    !selectedSkills.any(
                                          (s) =>
                                      s["skill_id"] ==
                                          skill["skill_id"],
                                    );
                              })
                                  .map<Map<String, dynamic>>(
                                    (e) => Map<String, dynamic>.from(e),
                              )
                                  .toList();
                            },
                            itemBuilder: (context, suggestion) {
                              return ListTile(
                                title: Text(suggestion["skill_name"]),
                              );
                            },
                            onSelected: (skill) {
                              setState(() {
                                selectedSkills.add({
                                  "skill_id": skill["skill_id"].toString(),
                                  "skill_name": skill["skill_name"].toString(),
                                });
                                skillsController.clear();
                              });
                            },
                            autoFlipDirection: false,
                            constraints: const BoxConstraints(maxHeight: 250),
                            decorationBuilder: (context, child) {
                              return Material(
                                color: Colors.white,
                                elevation: 4,
                                borderRadius: BorderRadius.circular(12),
                                child: child,
                              );
                            },
                            builder: (context, controller, focusNode) {
                              return TextField(
                                controller: controller,
                                focusNode: focusNode,
                                scrollPadding: const EdgeInsets.only(bottom: 200),
                                onTap: () {
                                  // if (focusNode.hasFocus) {
                                  //   focusNode.unfocus();
                                  // }
                                },
                                cursorHeight: 20,
                                cursorColor: Colors.grey,
                                decoration: InputDecoration(
                                  hintText: t('add_required_skills', fallback: "Add Required Skills"),
                                  hintStyle: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.add,
                                    size: 20,
                                    color: Colors.black54,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(13),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(13),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(13),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 12),

                          /// SELECTED SKILLS
                          if (selectedSkills.isNotEmpty)
                            Builder(
                              builder: (context) {
                                final skillsToShow = showAllSelectedSkills
                                    ? selectedSkills
                                    : selectedSkills.take(4).toList();

                                final remaining =
                                    selectedSkills.length - skillsToShow.length;

                                return Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    /// SKILL CHIPS
                                    ...skillsToShow.map((skill) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              skill["skill_name"]!,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  selectedSkills.remove(skill);
                                                });
                                              },
                                              child: const Icon(
                                                Icons.close,
                                                size: 16,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),

                                    /// +MORE CHIP
                                    if (remaining > 0 && !showAllSelectedSkills)
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            showAllSelectedSkills = true;
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          child: Text(
                                            "+$remaining",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          const SizedBox(height: 12),

                          /// SUGGESTED SKILLS
                          Text(
                            t('suggested_skills', fallback: "Suggested skills"),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Builder(
                            builder: (context) {
                              final suggested = suggestedSkillsFromApi;

                              final skillsToShow = showAllSuggestedSkills
                                  ? suggested
                                  : suggested.take(6).toList();

                              final remaining =
                                  suggested.length - skillsToShow.length;

                              return Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ...skillsToShow.map((skill) {
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedSkills.add(skill);
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                        child: Text(
                                          skill["skill_name"]!,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),

                                  if (remaining > 0 && !showAllSuggestedSkills)
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          showAllSuggestedSkills = true;
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                        child: Text(
                                          "+$remaining",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsGeometry.fromSTEB(15, 10, 15, 20),
              child: FullWidthButton(
                title: t('continue', fallback: "Continue"),
                isLoading: isLoading,
                onTap: () {
                  // Auto-add any unsubmitted question text
                  if (questionInputController.text.trim().isNotEmpty) {
                    setState(() {
                      questionControllers.add(
                        TextEditingController(
                          text: questionInputController.text.trim(),
                        ),
                      );
                      questionInputController.clear();
                    });
                  }

                  if (selectedProjectTypeKey == null || selectedSkills.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(t('select_project_type_and_skills', fallback: "Please select project type and skills")),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  /// PRINT SUCCESS
                  debugPrint("====== STEP 2 DATA SUCCESS ======");

                  debugPrint("Title: ${widget.title}");
                  debugPrint("Description: ${widget.description}");
                  debugPrint("Category ID: ${widget.categoryId}");
                  debugPrint("Sub Category ID: ${widget.subCategoryId}");
                  debugPrint("Category Name: ${widget.categoryName}");
                  debugPrint("Sub Category Name: ${widget.subCategoryName}");

                  debugPrint("Project Type Key: $selectedProjectTypeKey");

                  debugPrint("Selected Skills:");
                  for (var skill in selectedSkills) {
                    debugPrint(
                      "Skill ID: ${skill["skill_id"]}, Skill Name: ${skill["skill_name"]}",
                    );
                  }

                  debugPrint("Screening Questions: ${screeningQuestions.join(", ")}");

                  debugPrint("Cover Letter Required: $isCoverLetterRequired");

                  debugPrint("Attachment Name: ${widget.attachmentOriginalName}");

                  // Dismiss keyboard
                  FocusScope.of(context).unfocus();

                  debugPrint("====== NAVIGATING TO STEP 3 ======");

                  Navigator.push(
                    context,
                    smoothRoute(JobPostStepThree(
                      title: widget.title,
                      description: widget.description,

                      categoryId: widget.categoryId,
                      subCategoryId: widget.subCategoryId,

                      categoryName: widget.categoryName,
                      subCategoryName: widget.subCategoryName,

                      projectType: selectedProjectTypeKey!,
                      skills: selectedSkills,
                      screeningQuestions: screeningQuestions,
                      coverLetterRequired: isCoverLetterRequired,
                      attachmentOriginalName: widget.attachmentOriginalName,
                    ),),
                  );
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