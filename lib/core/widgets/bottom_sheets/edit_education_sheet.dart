import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_half_text_field.dart';
import '../textfields/pill_text_field.dart';
class EditEducationSheet extends StatefulWidget {
  const EditEducationSheet({Key? key}) : super(key: key);

  @override
  State<EditEducationSheet> createState() => _EditEducationSheetState();
}

class _EditEducationSheetState extends State<EditEducationSheet> {
  // --- Text Fields ---
  final _schoolCtrl = TextEditingController(text: "Ranchi University");
  final _degreeCtrl = TextEditingController(text: "Master of Computer Application");

  // --- Dropdown Values ---
  String? selectedStartMonth = "Dec";
  String? selectedStartYear = "2020";

  String? selectedEndMonth = "Aug";
  String? selectedEndYear = "2022";

  // --- Dropdown Lists ---
  final List<String> months = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];

  final List<String> years = List.generate(30, (index) => "${2025 - index}");

  @override
  void dispose() {
    _schoolCtrl.dispose();
    _degreeCtrl.dispose();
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
                'Edit Education',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  _label("School / University"),
                  const SizedBox(height: 8),
                  PillTextField(controller: _schoolCtrl, hintText: "Enter University"),
                  const SizedBox(height: 18),

                  _label("Degree / Course"),
                  const SizedBox(height: 8),
                  PillTextField(controller: _degreeCtrl, hintText: "Enter Degree"),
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
                    onTap: () {
                      Navigator.pop(context, {
                        'school': _schoolCtrl.text.trim(),
                        'degree': _degreeCtrl.text.trim(),
                        'startMonth': selectedStartMonth,
                        'startYear': selectedStartYear,
                        'endMonth': selectedEndMonth,
                        'endYear': selectedEndYear,
                      });
                    },
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
