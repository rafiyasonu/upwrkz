import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_text_field.dart';
import '../textfields/pill_half_text_field.dart';
import '../textfields/pill_dropdown_field.dart';

class AddExperienceSheet extends StatefulWidget {
  const AddExperienceSheet({Key? key}) : super(key: key);

  @override
  State<AddExperienceSheet> createState() => _AddExperienceSheetState();
}

class _AddExperienceSheetState extends State<AddExperienceSheet> {
  // Text Controllers
  final _jobTitleCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  // Dropdown Values
  String? jobType = "Select";
  String? workMode = "Select";
  String? startMonth;
  String? startYear;
  String? endMonth;
  String? endYear;


  // Dropdown Lists
  final List<String> jobTypes = [
    "Select",
    "Full time",
    "Part time",
    "Contract",
    "Internship",
    "Freelance",
  ];

  final List<String> workModes = [
    "Select",
    "Remote",
    "Work From Office",
    "Hybrid",
  ];


  final List<String> months = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];

  final List<String> years = List.generate(30, (i) => "${2025 - i}");

  @override
  void dispose() {
    _jobTitleCtrl.dispose();
    _companyCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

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
          color: AppColors.backgroundColor, // SAME GREEN BG
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ---------- HEADER ----------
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
                'Add Experience',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            // ----------- INPUT FORM ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [

                  _label("Job title"),
                  const SizedBox(height: 8),
                  PillTextField(controller: _jobTitleCtrl, hintText: "Job title"),
                  const SizedBox(height: 18),

                  _label("Company name"),
                  const SizedBox(height: 8),
                  PillTextField(controller: _companyCtrl, hintText: "Company name"),
                  const SizedBox(height: 18),

                  _label("Job type"),
                  const SizedBox(height: 8),
                  PillDropdownField(
                    value: jobType,
                    options: jobTypes,
                    onChanged: (v) => setState(() => jobType = v),
                  ),
                  const SizedBox(height: 18),

                  _label("Location"),
                  const SizedBox(height: 8),
                  PillTextField(controller: _locationCtrl, hintText: "Location"),
                  const SizedBox(height: 18),

                  _label("Work mode"),
                  const SizedBox(height: 8),
                  PillDropdownField(
                    value: workMode,
                    options: workModes,
                    onChanged: (v) => setState(() => workMode = v),
                  ),
                  const SizedBox(height: 18),

                  // -------- START DATE --------
                  _label("Start Date"),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      PillHalfTextField(
                        value: startMonth,
                        hintText: "Month",
                        items: months,
                        onChanged: (v) => setState(() => startMonth = v),
                      ),
                      const SizedBox(width: 10),
                      PillHalfTextField(
                        value: startYear,
                        hintText: "Year",
                        items: years,
                        onChanged: (v) => setState(() => startYear = v),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // -------- END DATE --------
                  _label("End Date"),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      PillHalfTextField(
                        value: endMonth,
                        hintText: "Month",
                        items: months,
                        onChanged: (v) => setState(() => endMonth = v),
                      ),
                      const SizedBox(width: 10),
                      PillHalfTextField(
                        value: endYear,
                        hintText: "Year",
                        items: years,
                        onChanged: (v) => setState(() => endYear = v),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // ------------ SAVE BTN -------------
                  FullWidthButton(
                    title: "Add Experience",
                    onTap: () {
                      Navigator.pop(context, {
                        'jobTitle': _jobTitleCtrl.text.trim(),
                        'company': _companyCtrl.text.trim(),
                        'jobType': jobType,
                        'location': _locationCtrl.text.trim(),
                        'workMode': workMode,
                        'startMonth': startMonth,
                        'startYear': startYear,
                        'endMonth': endMonth,
                        'endYear': endYear,
                      });
                    },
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
