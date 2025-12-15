import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:upwrkz/features/job_post/presentation/pages/job_post_step_three.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/back_continue_button.dart';
import '../../../../core/widgets/buttons/job_post_dropdown_field.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class JobPostStepTwo extends StatefulWidget {
  const JobPostStepTwo({super.key});

  @override
  State<JobPostStepTwo> createState() => _JobPostStepTwoState();
}

class _JobPostStepTwoState extends State<JobPostStepTwo> {
  final TextEditingController titleController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController descriptionController = TextEditingController();

  String? selectedProjecttype;

  List<String> projecttype = [
    "One time project",
    "Ongoing project",
    "Not sure",
  ];

  String? selectedSpeciality;

  List<String> Speciality = [
    "Data Science & Analytics",
    "Engineering & Architecture",
    "Design & Creative",
    "Education & Training",
    "Digital Marketing",
    "Legal",
    "Admin Support",
    "Marketing & Sales",
    "Accounting & Finance",
  ];

  final TextEditingController skillsController = TextEditingController();
  List<String> suggestedSkill = [
    "React",
    "Node.js",
    "UI/UX",
    "Flutter",
    "Dart",
    "Figma",
    "Python",
  ];
  // This holds the skills the user has added
  List<String> selectedSkill = [];
  // This is your "database" of possible skills to suggest
  final List<String> allSkill = [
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
                              fontSize: 18,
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
                              fontSize: 22,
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
                                fontSize: 18,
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
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ),
                    SizedBox(height: 20),
                    JobPostDropdownField(
                      label: "Project Type",
                      selectedValue: selectedProjecttype,
                      items: projecttype,
                      onChanged: (value) {
                        setState(() {
                          selectedProjecttype = value;
                        });
                      },
                    ),
                    const SizedBox(height: 15),
                    OnboardingTextField(
                      controller: titleController,
                      label: "Add screen question",
                    ),
                    const SizedBox(height: 15),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 100,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(color: AppColors.primary, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "+ Add",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // SKILL INPUT WITH SUGGESTIONS
                    TypeAheadField<String>(
                      suggestionsCallback: (pattern) {
                        return allSkill.where((skill) {
                          return skill.toLowerCase().contains(pattern.toLowerCase()) &&
                              !selectedSkill.contains(skill);
                        }).toList();
                      },

                      itemBuilder: (context, suggestion) {
                        return ListTile(
                          title: Text(suggestion),
                        );
                      },

                      onSelected: (suggestion) {
                        if (!selectedSkill.contains(suggestion)) {
                          setState(() => selectedSkill.add(suggestion));
                        }
                        skillsController.clear();
                      },

                      builder: (context, controller, focusNode) {
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,

                            // Label
                            labelText: "Add skills here",
                            floatingLabelBehavior: FloatingLabelBehavior.never,
                            labelStyle: const TextStyle(
                              color: Colors.grey, // <-- Changed label text color
                            ),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: const BorderSide(color: Colors.grey, width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: const BorderSide(color: Colors.grey, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: const BorderSide(color: Colors.grey, width: 1.5),
                            ),

                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                          ),
                        );

                      },
                    ),


                    const SizedBox(height: 10),

                    // SHOW SELECTED SKILLS AS CHIPS
                    Wrap(
                      spacing: 8,
                      children: selectedSkill.map((skill) {
                        return InputChip(
                          label: Text(skill),
                          onDeleted: () {
                            setState(() {
                              selectedSkill.remove(skill);
                            });
                          },
                        );
                      }).toList(),
                    ),

                    // ---------------------------
                    // SUGGESTED SKILLS SECTION
                    // ---------------------------
                    const SizedBox(height: 5),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Suggested skills",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                    SizedBox(height: 10),

                    Wrap(
                      spacing: 10,
                      children: suggestedSkill
                          .where((s) => !selectedSkill.contains(s)) // hide already selected
                          .map((s) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (!selectedSkill.contains(s)) {
                                selectedSkill.add(s);
                              }
                            });
                          },
                          child: Chip(
                            label: Text(s),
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
            ),
          ),
        ],
      ),
      bottomNavigationBar: BackContinueButton(
        onBack: () {
          Navigator.pop(context);
        },
        onContinue: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const JobPostStepThree()),
          );
        },
      ),
    );
  }

}
