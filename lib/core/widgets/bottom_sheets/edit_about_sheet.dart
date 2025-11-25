import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_description_field.dart';
import '../textfields/pill_text_field.dart';

class EditAboutSheet extends StatefulWidget {
  const EditAboutSheet({Key? key}) : super(key: key);

  @override
  State<EditAboutSheet> createState() => _EditAboutSheetState();
}

class _EditAboutSheetState extends State<EditAboutSheet> {
  final _hourlyRateCtrl = TextEditingController(text: '\$ 5.00');
  final _availabilityCtrl = TextEditingController(text: '30 hr/week');
  final _descriptionCtrl = TextEditingController(
      text:
      'Hi, I am Mobile App Developer with total experience of 3 years. '
          'I build apps using Flutter and Dart. '
          'I am also skilled in HTML, CSS, Wordpress and Figma.'
  );

  @override
  void dispose() {
    _hourlyRateCtrl.dispose();
    _availabilityCtrl.dispose();
    _descriptionCtrl.dispose();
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
                'Edit About',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  _label('Hourly Rate'),
                  const SizedBox(height: 8),
                  PillTextField(controller: _hourlyRateCtrl, hintText: "\$ 5.00"),
                  const SizedBox(height: 18),

                  _label('Availability'),
                  const SizedBox(height: 8),
                  PillTextField(controller: _availabilityCtrl, hintText: "30 hr/week"),
                  const SizedBox(height: 18),

                  _label('Description'),
                  const SizedBox(height: 8),
                  PillDescriptionField(
                    controller: _descriptionCtrl,
                    hintText: "Write about yourself...",
                  ),
                  const SizedBox(height: 30),


                  // Submit button
                  FullWidthButton(
                    title: "Submit",
                    onTap: () {
                      Navigator.pop(context, {
                        'hourlyRate': _hourlyRateCtrl.text.trim(),
                        'availability': _availabilityCtrl.text.trim(),
                        'description': _descriptionCtrl.text.trim(),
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
