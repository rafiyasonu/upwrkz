import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/education.dart';

import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../../core/widgets/textfields/onboarding_half_dropdown.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../../core/widgets/buttons/two_action_button.dart';

class AddEducation extends StatefulWidget {
  const AddEducation({super.key});

  @override
  State<AddEducation> createState() => _AddEducationState();
}

class _AddEducationState extends State<AddEducation> {
  final TextEditingController schoolController = TextEditingController();
  final TextEditingController degreeController = TextEditingController();

  String? startMonth;
  String? startYear;
  String? endMonth;
  String? endYear;

  final List<String> months = [
    "Month", "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];

  final List<String> years = [
    "Year", "2018", "2019", "2020", "2021", "2022", "2023", "2024"
  ];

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
                builder: (_) => const Education(),
              ),
            );
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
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
                  "Add your education",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // ---- School TextField ----
              OnboardingTextField(
                controller: schoolController,
                label: "School / College",
              ),
              const SizedBox(height: 15),

              // ---- Degree TextField ----
              OnboardingTextField(
                controller: degreeController,
                label: "Degree",
              ),
              const SizedBox(height: 15),

              const Text("Start Date",
                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 13)),

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: OnboardingHalfDropdown(
                      value: startMonth,
                      items: months,
                      onChanged: (value) {
                        setState(() => startMonth = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OnboardingHalfDropdown(
                      value: startYear,
                      items: years,
                      onChanged: (value) {
                        setState(() => startYear = value);
                      },
                    ),
                  ),
                ],
              ),


              const SizedBox(height: 15),

              const Text("End Date",
                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 13)),

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: OnboardingHalfDropdown(
                      value: startMonth,
                      items: months,
                      onChanged: (value) {
                        setState(() => startMonth = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OnboardingHalfDropdown(
                      value: startYear,
                      items: years,
                      onChanged: (value) {
                        setState(() => startYear = value);
                      },
                    ),
                  ),
                ],
              ),

            ],
          ),
        ),
      ),
    );
  }

}
