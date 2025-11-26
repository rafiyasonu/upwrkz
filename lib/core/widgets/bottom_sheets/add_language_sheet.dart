import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_dropdown_field.dart';

class AddLanguageSheet extends StatefulWidget {
  const AddLanguageSheet({Key? key}) : super(key: key);

  @override
  State<AddLanguageSheet> createState() => _AddLanguageSheetState();
}

class _AddLanguageSheetState extends State<AddLanguageSheet> {
  String? selectedLanguage = "Select Language";

  final List<String> languages = [
    "Select Language",
    "English",
    "Hindi",
    "Bengali",
    "Urdu",
    "Tamil",
    "Telugu",
    "Kannada",
    "Gujarati",
    "Spanish",
    "German",
  ];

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
                'Add Language',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            // ----------- FORM ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  const SizedBox(height: 8),

                  PillDropdownField(
                    value: selectedLanguage,
                    options: languages,
                    onChanged: (value) {
                      setState(() => selectedLanguage = value);
                    },
                  ),

                  const SizedBox(height: 25),

                  FullWidthButton(
                    title: "Add Language",
                    onTap: () {
                      Navigator.pop(context, {
                        "language": selectedLanguage,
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
