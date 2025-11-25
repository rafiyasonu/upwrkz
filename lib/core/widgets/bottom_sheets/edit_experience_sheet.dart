import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_text_field.dart';
import '../textfields/pill_half_text_field.dart';
import '../textfields/pill_dropdown_field.dart';

class EditExperienceSheet extends StatefulWidget {
  const EditExperienceSheet({Key? key}) : super(key: key);

  @override
  State<EditExperienceSheet> createState() => _EditExperienceSheetState();
}

class _EditExperienceSheetState extends State<EditExperienceSheet> {
  final _roleCtrl = TextEditingController(text: "Mobile App Developer");
  final _companyCtrl = TextEditingController(text: "Originatesoft Pvt. Ltd.");
  final _locationCtrl = TextEditingController(text: "Kolkata, West Bengal");

  // Dropdown values
  String? selectedJobType = "Full time";
  String? selectedWorkType = "Work From Office";
  String? selectedStartMonth = "Nov";
  String? selectedStartYear = "2024";
  String? selectedEndMonth;
  String? selectedEndYear;

  // Dropdown options
  final List<String> jobTypeOptions = [
    "Full time",
    "Part time",
    "Contract",
    "Internship",
    "Freelance",
  ];

  final List<String> workTypeOptions = [
    "Remote",
    "Work From Office",
    "Hybrid",
  ];

  final List<String> months = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];

  final List<String> years = List.generate(30, (index) => "${2025 - index}");

  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 2),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const Text(
                'Edit Experience',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  _label("Job Role"),
                  const SizedBox(height: 8),
                  PillTextField(controller: _roleCtrl, hintText: "Enter Job Role"),
                  const SizedBox(height: 18),

                  _label("Company"),
                  const SizedBox(height: 8),
                  PillTextField(controller: _companyCtrl, hintText: "Enter Company Name"),
                  const SizedBox(height: 18),

                  _label("Job Type"),
                  const SizedBox(height: 8),
                  PillDropdownField(
                    value: selectedJobType,
                    options: jobTypeOptions,
                    onChanged: (v) => setState(() => selectedJobType = v),
                  ),
                  const SizedBox(height: 18),

                  _label("Location"),
                  const SizedBox(height: 8),
                  PillTextField(controller: _locationCtrl, hintText: "City, Country"),
                  const SizedBox(height: 18),

                  _label("Work Mode"),
                  const SizedBox(height: 8),
                  PillDropdownField(
                    value: selectedWorkType,
                    options: workTypeOptions,
                    onChanged: (v) => setState(() => selectedWorkType = v),
                  ),
                  const SizedBox(height: 18),

                  _label("Start Date"),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      PillHalfTextField(
                        value: selectedStartMonth,
                        hintText: "Month",
                        items: months,
                        onChanged: (v) => setState(() => selectedStartMonth = v),
                      ),
                      const SizedBox(width: 10),
                      PillHalfTextField(
                        value: selectedStartYear,
                        hintText: "Year",
                        items: years,
                        onChanged: (v) => setState(() => selectedStartYear = v),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  _label("End Date"),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      PillHalfTextField(
                        value: selectedEndMonth,
                        hintText: "Month",
                        items: months,
                        onChanged: (v) => setState(() => selectedEndMonth = v),
                      ),
                      const SizedBox(width: 10),
                      PillHalfTextField(
                        value: selectedEndYear,
                        hintText: "Year",
                        items: years,
                        onChanged: (v) => setState(() => selectedEndYear = v),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                  FullWidthButton(
                    title: "Save",
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
