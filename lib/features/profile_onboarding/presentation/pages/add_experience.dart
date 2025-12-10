import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/experience.dart';

import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../../core/widgets/textfields/onboarding_half_dropdown.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../../core/widgets/buttons/two_action_button.dart';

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

  String? selectedWorkmode;

  List<String> workmode = [
    "Full time",
    "Part time",
    "Freelance",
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
            builder: (_) => const Experience(),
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
                  "Add your experience",
                  style: TextStyle(
                    fontSize: 18,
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
              OnboardingDropdownField(
                value: selectedJobtype,
                hintText: "Select category",
                items: jobtype,
                onChanged: (value) {
                  setState(() {
                    selectedJobtype = value!;
                  });
                },
              ),
        const SizedBox(height: 15),
              OnboardingTextField(
          controller: locationController,
          label: "Location",
        ),
        const SizedBox(height: 15),
              OnboardingDropdownField(
                value: selectedWorkmode,
                hintText: "Select category",
                items: workmode,
                onChanged: (value) {
                  setState(() {
                    selectedJobtype = value!;
                  });
                },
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

  Widget _dropdown(String? value, List<String> items, Function(String?) onChange) {
    return DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        isExpanded: true,
        value: value,

        hint: Text(
          items.first,
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),

        items: items
            .map((e) => DropdownMenuItem<String>(
          value: e,
          child: Text(
            e,
            style: const TextStyle(color: Colors.black),
          ),
        ))
            .toList(),

        onChanged: onChange,

        // 🔽 CHANGE DROPDOWN ARROW COLOR HERE
        iconStyleData: IconStyleData(
          icon: const Icon(
            Icons.arrow_drop_down,
            color: Colors.grey,   // <-- your color here
            size: 22,
          ),
        ),

        // BUTTON STYLE
        buttonStyleData: ButtonStyleData(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.black12),
          ),
        ),

        // DROPDOWN STYLE
        dropdownStyleData: DropdownStyleData(
          maxHeight: 200,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),

          scrollbarTheme: ScrollbarThemeData(
            radius: const Radius.circular(8),
            thickness: MaterialStateProperty.all(4),
            thumbColor: MaterialStateProperty.all(Colors.grey.shade400),
          ),
        ),

        menuItemStyleData: const MenuItemStyleData(
          height: 42,
        ),
      ),
    );
  }


}