import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

import '../../constants/colors.dart';
import '../../../Utils/auth_user.dart';
import '../buttons/full_width_button.dart';
import '../textfields/onboarding_dropdown_field.dart';
import '../textfields/onboarding_textfield.dart';

class EditRequiredDetailsSheet extends StatefulWidget {
  final String projectType;
  final List<Map<String, String>> skills;
  final List<String> screeningQuestions;
  final bool coverLetterRequired;

  const EditRequiredDetailsSheet({
    super.key,
    required this.projectType,
    required this.skills,
    required this.screeningQuestions,
    required this.coverLetterRequired,
  });

  @override
  State<EditRequiredDetailsSheet> createState() =>
      _EditRequiredDetailsSheetState();
}

class _EditRequiredDetailsSheetState
    extends State<EditRequiredDetailsSheet> {
  final AuthUser _authUser = AuthUser();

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
    if (questionControllers.isEmpty) {
      questionControllers.add(TextEditingController());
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

      projectTypeMap = data["all_projectType"];
      skillList = data["all_skills"];

      selectedProjectTypeKey = projectTypeMap.keys.firstWhere(
            (k) => projectTypeMap[k]["name"] == widget.projectType,
        orElse: () => widget.projectType,
      );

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
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.only(bottom: 20,),
        decoration: const BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),

        child: Column(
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
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsetsGeometry.fromSTEB(15, 0, 15, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OnboardingDropdownField(
                        value: selectedProjectTypeKey != null
                            ? projectTypeMap[selectedProjectTypeKey]["name"]
                            : null,
                        hintText: "Project type",
                        items: projectTypeMap.values
                            .map<String>((e) => e["name"].toString())
                            .toList(),
                        onChanged: (value) {
                          final key = projectTypeMap.keys
                              .firstWhere((k) => projectTypeMap[k]["name"] == value);
                          setState(() => selectedProjectTypeKey = key);
                        },
                      ),
                      const SizedBox(height: 16),

                      /// SCREEN QUESTIONS (UNCHANGED UX)
                      _screenQuestionBox(),

                      const SizedBox(height: 16),

                      /// SKILLS (FULL STEP TWO CLONE)
                      _skillBox(),

                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            FullWidthButton(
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
          ],
        ),
      ),
    );
  }

  /// ---------------- SCREEN QUESTIONS ----------------
  Widget _screenQuestionBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Add screen questions",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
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
                      child: const Icon(Icons.close,
                          color: Colors.redAccent, size: 22),
                    ),
                  ],
                ),
              );
            }),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  questionControllers.add(TextEditingController());
                });
              },
              child: _addButton(),
            ),
          ),
          Row(
            children: [
              Checkbox(
                value: isCoverLetterRequired,
                activeColor: AppColors.primary,
                onChanged: (val) =>
                    setState(() => isCoverLetterRequired = val ?? false),
              ),
              const Text("Required cover letter"),
            ],
          ),
        ],
      ),
    );
  }

  /// ---------------- SKILLS ----------------
  Widget _skillBox() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Add skills here",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),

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
                    (skill) => Map<String, dynamic>.from(skill),
              )
                  .toList();
            },
            itemBuilder: (_, suggestion) =>
                ListTile(title: Text(suggestion["skill_name"])),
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
    );
  }

  Widget _addButton() {
    return Container(
      width: 80,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: AppColors.primary, width: 1.2),
      ),
      child: const Text("+ Add",
          style: TextStyle(
              color: AppColors.primary, fontWeight: FontWeight.w600)),
    );
  }
}