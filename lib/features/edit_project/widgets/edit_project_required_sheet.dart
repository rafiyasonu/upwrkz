import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

import '../../../core/constants/colors.dart';
import '../../../Utils/auth_user.dart';
import '../../../core/widgets/buttons/full_width_button.dart';
import '../../../core/widgets/textfields/onboarding_dropdown_field.dart';

class ProjectEditRequiredSheet extends StatefulWidget {
  final String projectType;
  final List<Map<String, String>> skills;
  final List<String> screeningQuestions;
  final bool coverLetterRequired;

  const ProjectEditRequiredSheet({
    super.key,
    required this.projectType,
    required this.skills,
    required this.screeningQuestions,
    required this.coverLetterRequired,
  });

  @override
  State<ProjectEditRequiredSheet> createState() =>
      _ProjectEditRequiredSheetState();
}

class _ProjectEditRequiredSheetState
    extends State<ProjectEditRequiredSheet> {
  final AuthUser _authUser = AuthUser();
  bool showAllSelectedSkills = false;
  bool showAllSuggestedSkills = false;

  /// API DATA
  Map<String, dynamic> projectTypeMap = {};
  List<dynamic> skillList = [];

  /// SELECTED
  String? selectedProjectTypeKey;
  List<Map<String, String>> selectedSkills = [];

  /// SCREEN QUESTIONS
  final List<TextEditingController> questionControllers = [];

  bool isCoverLetterRequired = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    selectedSkills = List.from(widget.skills);
    isCoverLetterRequired = widget.coverLetterRequired;

    for (final q in widget.screeningQuestions) {
      questionControllers.add(TextEditingController(text: q));
    }

    _loadOptions();
  }

  Future<void> _loadOptions() async {
    setState(() => isLoading = true);

    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/postproject_option",
      requireAuth: true,
    );

    setState(() => isLoading = false);

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"];

      projectTypeMap = data["all_projectType"] ?? {};
      skillList = data["all_skills"] ?? [];

      selectedProjectTypeKey = projectTypeMap.keys.cast<String?>().firstWhere(
            (k) => projectTypeMap[k]?["name"] == widget.projectType,
        orElse: () => null,
      );

      // If not found by name, it might already be a key (ID)
      if (selectedProjectTypeKey == null && projectTypeMap.containsKey(widget.projectType)) {
        selectedProjectTypeKey = widget.projectType;
      }

      setState(() {});
    }
  }

  List<Map<String, String>> get suggestedSkillsFromApi {
    return skillList
        .where((skill) =>
    !selectedSkills.any((s) => s["skill_id"] == skill["skill_id"]))
        .map<Map<String, String>>((skill) => {
      "skill_id": skill["skill_id"].toString(),
      "skill_name": skill["skill_name"].toString(),
    })
        .toList();
  }

  @override
  void dispose() {
    for (final c in questionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String? displayProjectType;
    if (selectedProjectTypeKey != null && projectTypeMap.containsKey(selectedProjectTypeKey)) {
      displayProjectType = projectTypeMap[selectedProjectTypeKey]?["name"]?.toString();
    }
    
    // Fallback to widget.projectType if ID not found in map or name is null
    displayProjectType ??= widget.projectType;
    
    // Final fallback to avoid null value in dropdown if both are empty/null
    if (displayProjectType.isEmpty) displayProjectType = null;

    final projectTypeItems = projectTypeMap.values
        .map<String>((e) => e["name"]?.toString() ?? "")
        .where((e) => e.isNotEmpty)
        .toList();

    // Ensure displayProjectType is in items to prevent dropdown crash
    if (displayProjectType != null && !projectTypeItems.contains(displayProjectType)) {
      projectTypeItems.insert(0, displayProjectType!);
    }

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 10,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF6F4F1),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            color: Colors.white,
            child: Center(
              child: const Text(
                "Edit Required Details",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 20),

          /// PROJECT TYPE
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OnboardingDropdownField(
                    value: displayProjectType,
                    hintText: "Project type",
                    items: projectTypeItems,
                    onChanged: (value) {
                      final key = projectTypeMap.keys
                          .firstWhere((k) => projectTypeMap[k]["name"] == value, orElse: () => "");
                      setState(() => selectedProjectTypeKey = key);
                    },
                  ),
                  const SizedBox(height: 16),

                  /// SCREEN QUESTIONS (UNCHANGED UX)
                  _screenQuestionBox(),

                  const SizedBox(height: 16),

                  /// SKILLS (FULL STEP TWO CLONE)
                  _skillBox(),
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: FullWidthButton(
              title: "Save Changes",
              onTap: () {
                Navigator.pop(context, {
                  "projectType": selectedProjectTypeKey,
                  "skills": selectedSkills,
                  "screeningQuestions": questionControllers
                      .map((e) => e.text.trim())
                      .where((e) => e.isNotEmpty)
                      .toList(),
                  "coverLetterRequired": isCoverLetterRequired,
                });
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  /// ---------------- SCREEN QUESTIONS ----------------
  Widget _screenQuestionBox() {
    final TextEditingController questionInputController = TextEditingController();

    return Column(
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

              Expanded(
                child: TextField(
                  controller: questionInputController,
                  decoration: const InputDecoration(
                    hintText: "Add Screen Question (Optional)",
                    hintStyle:
                    TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    border: InputBorder.none,
                  ),
                ),
              ),

              GestureDetector(
                onTap: () {
                  if (questionInputController.text.trim().isEmpty) return;

                  setState(() {
                    questionControllers.add(
                      TextEditingController(
                        text: questionInputController.text.trim(),
                      ),
                    );

                    questionInputController.clear();
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: AppColors.primary,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              )
            ],
          ),
        ),

        const SizedBox(height: 12),

        /// QUESTION LIST
        if (questionControllers.isNotEmpty)
        Column(
          children: List.generate(questionControllers.length, (index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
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
                        questionControllers[index].dispose();
                        questionControllers.removeAt(index);
                      });
                    },
                    child: const Icon(
                      Icons.close,
                      color: Colors.green,
                      size: 20,
                    ),
                  )
                ],
              ),
            );
          }),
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
    );
  }

  /// ---------------- SKILLS ----------------
  Widget _skillBox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        /// ADD SKILLS FIELD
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
                .map<Map<String, dynamic>>(
                    (e) => Map<String, dynamic>.from(e))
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
            });
          },
          builder: (context, controller, focusNode) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              cursorHeight: 20,
              cursorColor: Colors.grey,
              decoration: InputDecoration(
                hintText: "Add Required Skills",
                hintStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                prefixIcon: const Icon(
                  Icons.add,
                  size: 20,
                  color: Colors.black54,
                ),
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: BorderSide(color: Colors.grey.shade300),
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

              final remaining = selectedSkills.length - skillsToShow.length;

              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [

                  /// SKILL CHIPS
                  ...skillsToShow.map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            skill["skill_name"]!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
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
                              color: Colors.black54,
                            ),
                          )
                        ],
                      ),
                    );
                  }),

                  /// +MORE COUNTER
                  if (remaining > 0 && !showAllSelectedSkills)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          showAllSelectedSkills = true;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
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

        const SizedBox(height: 12),

        /// SUGGESTED SKILLS
        const Text(
          "Suggested skills",
          style: TextStyle(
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
                : suggested.take(4).toList();

            final remaining = suggested.length - skillsToShow.length;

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
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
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

                /// +MORE COUNTER
                if (remaining > 0 && !showAllSuggestedSkills)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        showAllSuggestedSkills = true;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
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
    );
  }
}
