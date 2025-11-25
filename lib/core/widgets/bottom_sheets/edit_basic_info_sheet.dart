import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_dropdown_field.dart';
import '../textfields/pill_text_field.dart';

class EditBasicInfoSheet extends StatefulWidget {
  const EditBasicInfoSheet({Key? key}) : super(key: key);

  @override
  State<EditBasicInfoSheet> createState() => _EditBasicInfoSheetState();
}

class _EditBasicInfoSheetState extends State<EditBasicInfoSheet> {
  final _nameCtrl = TextEditingController(text: 'Rafiya Parween');
  final _designationCtrl = TextEditingController(text: 'Mobile App Developer');

  String? selectedCountry = "India";
  List<String> countries = [
    "India", "USA", "UK", "Canada", "Australia", "Dubai", "Germany", "France"
  ];

  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 2.0),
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 1),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const Text(
                'Edit Basic Info',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  _label('Name'),
                  const SizedBox(height: 8),
                  PillTextField(controller: _nameCtrl, hintText: "Rafiya Parween"),
                  const SizedBox(height: 18),

                  _label('Designation'),
                  const SizedBox(height: 8),
                  PillTextField(controller: _designationCtrl, hintText: "Mobile App Developer"),
                  const SizedBox(height: 18),

                  _label('Country'),
                  const SizedBox(height: 8),
                  PillDropdownField(
                    value: selectedCountry,
                    options: countries,
                    onChanged: (value) => setState(() => selectedCountry = value),
                  ),

                  const SizedBox(height: 30),

                  // Submit button
                  FullWidthButton(
                    title: "Submit",
                    onTap: () {
                      // Handle navigation here
                      // Navigator.push(
                      //   context,
                      //   MaterialPageRoute(
                      //     builder: (_) => Profile(),
                      //     settings: const RouteSettings(name: '/profile'),
                      //   ),
                      // );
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
