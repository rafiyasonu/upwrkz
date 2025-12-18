import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/buttons/two_action_button.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import 'add_experience.dart';

class Skills extends StatefulWidget {
  const Skills({super.key});

  @override
  State<Skills> createState() => _SkillsState();
}

class _SkillsState extends State<Skills> {
  String? selectedCategory;
  final TextEditingController skillController = TextEditingController();

  List<String> categories = [
    "Frontend",
    "Backend",
    "Mobile",
    "Design",
    "Marketing",
  ];

  List<String> suggestedSkills = [
    "React",
    "Node.js",
    "UI/UX",
    "Flutter",
    "Dart",
    "Figma",
    "Python",
    "Java",
  ];


  // This holds the skills the user has added
  List<String> selectedSkills = [];

  // This is your "database" of possible skills to suggest
  final List<String> allSkills = [
    "HTML",
    "CSS",
    "JavaScript",
    "React",
    "Flutter",
    "Dart",
    "Node.js",
    "Python",
    "UI/UX",
    "Angular",
    "Vue",
    // add more as needed
  ];

  @override
  void dispose() {
    skillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      resizeToAvoidBottomInset: false,   // ⭐ prevents pushing UI up
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(15, 0, 15, 40),
        child: TwoActionButtons(
          leftText: "<  Back",
          rightText: "Continue",
          onLeftTap: () => Navigator.pop(context),
          onRightTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddExperience(),
              ),
            );
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical:10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context); // ← Go back
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          6,
                          0,
                          0,
                          0,
                        ),
                        child: Icon(
                          Icons.arrow_back_ios,
                          size: 18, // optional: reduce size so it fits nicely
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(0, 20, 0, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        "1",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(0, 5, 0, 0),
                      child: const Text(
                        "/",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 0, 0),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Text(
                          "4",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Section Title
              Center(
                child: const Text(
                  "Add your skills",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 25),
              // CATEGORY FIELD

              OnboardingDropdownField(
                value: selectedCategory,
                hintText: "Select category",
                items: categories,
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),


              const SizedBox(height: 15),

              // SKILL INPUT WITH SUGGESTIONS
              TypeAheadField<String>(
                suggestionsCallback: (pattern) {
                  return allSkills.where((skill) {
                    return skill.toLowerCase().contains(pattern.toLowerCase()) &&
                        !selectedSkills.contains(skill);
                  }).toList();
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
                      labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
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
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    ),
                  );
                },

                itemBuilder: (context, suggestion) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: const BoxDecoration(
                    ),
                    child: Text(
                      suggestion,
                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  );
                },

                onSelected: (suggestion) {
                  if (!selectedSkills.contains(suggestion)) {
                    setState(() => selectedSkills.add(suggestion));
                  }
                  skillController.clear();
                },

                // ⭐ Custom dropdown box (replacement for SuggestionsBoxDecoration)
                decorationBuilder: (context, child) {
                  return Material(
                    elevation: 5,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxHeight: 185, // scrollable dropdown
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: child,
                      ),
                    )

                  );
                },

              ),

              const SizedBox(height: 10),

              // SHOW SELECTED SKILLS AS CHIPS
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: selectedSkills.map((skill) {
                  return InputChip(
                    label: Text(skill),
                    onDeleted: () {
                      setState(() {
                        selectedSkills.remove(skill);
                      });
                    },
                  );
                }).toList(),
              ),

              // ---------------------------
          // SUGGESTED SKILLS SECTION
          // ---------------------------
              const SizedBox(height: 8),

              const Text(
                "Suggested skills",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 10),

              Wrap(
                spacing: 8,
                children: suggestedSkills
                    .where((s) => !selectedSkills.contains(s)) // hide already selected
                    .map((s) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (!selectedSkills.contains(s)) {
                          selectedSkills.add(s);
                        }
                      });
                    },
                    child: Chip(
                      label: Text(s),
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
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
      ),
    );
  }

}
