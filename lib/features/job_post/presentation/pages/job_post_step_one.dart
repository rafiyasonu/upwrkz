import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/features/job_post/presentation/pages/job_post_step_two.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/back_continue_button.dart';
import '../../../../core/widgets/buttons/job_post_dropdown_field.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class JobPostStepOne extends StatefulWidget {
  const JobPostStepOne({super.key});

  @override
  State<JobPostStepOne> createState() => _JobPostStepOneState();
}

class _JobPostStepOneState extends State<JobPostStepOne> {
  final TextEditingController titleController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController descriptionController = TextEditingController();

  String? selectedJobcategory;

  List<String> jobcategory = [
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
          Padding(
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
                        "1",
                        style: TextStyle(
                            fontSize: 18,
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
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 0, 0),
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
                    "Fill the project details",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 20,),
                OnboardingTextField(
                  controller: titleController,
                  label: "Job Title",
                ),
                const SizedBox(height: 15),
                JobPostDropdownField(
                  label: "Category",
                  selectedValue: selectedJobcategory,
                  items: jobcategory,
                  onChanged: (value) {
                    setState(() {
                      selectedJobcategory = value;
                    });
                  },
                ),

                const SizedBox(height: 15),
                JobPostDropdownField(
                  label: "Speciality",
                  selectedValue: selectedSpeciality,
                  items: Speciality,
                  onChanged: (value) {
                    setState(() {
                      selectedSpeciality = value;
                    });
                  },
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),

                    // 👇 Added Border Here
                    border: Border.all(
                      color: Colors.grey,
                      width: 1.5,
                    ),
                  ),
                  child: TextField(
                    controller: descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: "Description",
                      hintStyle: TextStyle(
                        color: Colors.grey, // change color here
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                fileUploadBox(),
              ],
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
            MaterialPageRoute(builder: (context) => const JobPostStepTwo()),
          );
        },
      ),

    );
  }

  Widget fileUploadBox() {
    return DottedBorder(
      color: Colors.black45,
      strokeWidth: 1.2,
      dashPattern: [6, 4], // 6 = dash length, 4 = gap
      borderType: BorderType.RRect,
      radius: const Radius.circular(14),
      child: Container(
        height: 120,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.cloud_upload, size: 40, color: Colors.green),
            SizedBox(height: 8),
            Text("Project Attachment"),
            SizedBox(height: 4),
            Text("Upload File", style: TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }

}