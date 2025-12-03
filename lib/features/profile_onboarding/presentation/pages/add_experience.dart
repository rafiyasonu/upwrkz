import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/buttons/back_continue_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../../core/widgets/buttons/two_action_button.dart';
import 'experience.dart';

class AddExperience extends StatefulWidget{
   const AddExperience({super.key});

  @override
  State<AddExperience> createState() => _AddExperienceState();
}

class _AddExperienceState extends State<AddExperience>{
  final TextEditingController jobtitleController = TextEditingController();
  final TextEditingController companynameController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  String? selectedJobtype;

  List<String> jobtype = [
    "Frontend",
    "Backend",
    "Mobile",
    "Design",
    "Marketing",
  ];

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
  body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                      width: 30,
                      height: 30,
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
                          size: 20, // optional: reduce size so it fits nicely
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 0, 0),
          child: Row(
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
        ),

        const SizedBox(height: 5),

        // Section Title
        Center(
          child: const Text(
            "Add your Experience",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        const SizedBox(height: 25),

              OnboardingTextField(
          controller: jobtitleController,
          label: "Job title",
        ),
        const SizedBox(height: 15),

              OnboardingTextField(
          controller: companynameController,
          label: "Company name",
        ),
        const SizedBox(height: 15),
        jobtypeField(),
        const SizedBox(height: 15),
              OnboardingTextField(
          controller: locationController,
          label: "Location",
        ),
        const SizedBox(height: 15),
        workmodeField(),
        const SizedBox(height: 15),


        const Text("Start Date",
            style: TextStyle(fontWeight: FontWeight.w600)),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(child: _dropdown(startMonth, months, (value) {
              setState(() => startMonth = value);
            })),
            const SizedBox(width: 12),
            Expanded(child: _dropdown(startYear, years, (value) {
              setState(() => startYear = value);
            })),
          ],
        ),

        const SizedBox(height: 15),

        const Text("End Date",
            style: TextStyle(fontWeight: FontWeight.w600)),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(child: _dropdown(endMonth, months, (value) {
              setState(() => endMonth = value);
            })),
            const SizedBox(width: 12),
            Expanded(child: _dropdown(endYear, years, (value) {
              setState(() => endYear = value);
            })),
          ],
        ),
        const Spacer(),
        TwoActionButtons(
          leftText: "<  Back",
          rightText: "Continue",
          onLeftTap: () {
            Navigator.pop(context);
          },
          onRightTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const Experience(),
                settings: const RouteSettings(name: '/experience'),
              ),
            );
          },
        ),
            ],
          ),
      )
  ),
);
  }

  Widget jobtypeField() {
    return InputDecorator(
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        labelText: "Select category",
        floatingLabelBehavior: FloatingLabelBehavior.never,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.grey, width: 1.5),
          borderRadius: BorderRadius.circular(30),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.grey, width: 1.5),
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedJobtype,
          isExpanded: true,
          hint: const Text("Select job type", style: TextStyle(color: Colors.black54)),
          items: jobtype.map((cat) {
            return DropdownMenuItem(
              value: cat,
              child: Text(cat, style: const TextStyle(color: Colors.black87)),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedJobtype = value;
            });
          },
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
        ),
      ),
    );
  }

  Widget workmodeField() {
    return InputDecorator(
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        labelText: "Select category",
        floatingLabelBehavior: FloatingLabelBehavior.never,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.grey, width: 1.5),
          borderRadius: BorderRadius.circular(30),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.grey, width: 1.5),
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedJobtype,
          isExpanded: true,
          hint: const Text("Select work mode", style: TextStyle(color: Colors.black54)),
          items: jobtype.map((cat) {
            return DropdownMenuItem(
              value: cat,
              child: Text(cat, style: const TextStyle(color: Colors.black87)),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedJobtype = value;
            });
          },
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _dropdown(String? value, List<String> items, Function(String?) onChange) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey, width: 1.5),
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
      child: DropdownButton(
        isExpanded: true,
        underline: const SizedBox(),
        value: value,
        hint: Text(items.first),
        items: items.map((e) =>
            DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChange,
      ),
    );
  }

}