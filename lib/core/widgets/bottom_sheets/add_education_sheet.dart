import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_text_field.dart';
import '../textfields/pill_half_text_field.dart';

class AddEducationSheet extends StatefulWidget {
  const AddEducationSheet({Key? key}) : super(key: key);

  @override
  State<AddEducationSheet> createState() => _AddEducationSheetState();
}

class _AddEducationSheetState extends State<AddEducationSheet> {
  final _schoolCtrl = TextEditingController();
  final _degreeCtrl = TextEditingController();

  String? selectedStartMonth;
  String? selectedStartYear;
  String? selectedEndMonth;
  String? selectedEndYear;

  final List<String> months = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];

  final List<String> years =
  List.generate(30, (index) => "${2025 - index}");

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
          color: AppColors.backgroundColor, // SAME AS EDIT SHEET
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header UI EXACTLY SAME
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
                'Add Education',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  _label("School / College"),
                  const SizedBox(height: 8),
                  PillTextField(controller: _schoolCtrl, hintText: "School / College"),
                  const SizedBox(height: 18),

                  _label("Degree"),
                  const SizedBox(height: 8),
                  PillTextField(controller: _degreeCtrl, hintText: "Degree"),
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
                    title: "Add Education",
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
