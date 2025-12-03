import 'package:flutter/material.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/skills.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';

class About extends StatefulWidget {
  const About({super.key});

  @override
  State<About> createState() => _AboutState();
}

class _AboutState extends State<About> {
  final TextEditingController designationController = TextEditingController();
  final TextEditingController aboutController = TextEditingController();

  String? experience;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(0, 30, 0, 0),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: Colors.black, // default text color
                      height: 1.3
                    ),
                    children: [
                      const TextSpan(text: "Welcome to "),
                      TextSpan(
                        text: "Upwrkz, ",
                        style: const TextStyle(
                          color: AppColors.primary,
                        ),
                      ),
                      const TextSpan(text: "Please complete your profile"),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 50),

              // ---- Page Indicator ----
              Row(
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

              const SizedBox(height: 5),

              // Section Title
              Center(
                child: const Text(
                  "Add about yourself",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Designation Field
              OnboardingTextField(
                controller: designationController,
                label: "Your Designation",
              ),
              const SizedBox(height: 15),

              // Experience Dropdown
              experienceField(),

              const SizedBox(height: 15),

              // About Yourself Textarea
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),

            // 👇 Added Border Here
            border: Border.all(
              color: Colors.grey,
              width: 1.5,
            ),
          ),
          child: TextField(
            controller: aboutController,
            maxLines: 4,
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: "Write about yourself",
              hintStyle: TextStyle(
                color: Colors.grey, // change color here
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),

              // Continue Button
              FullWidthButton(
                title: "Continue",
                onTap: () {
                  // Handle navigation here
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const Skills(),
                      settings: const RouteSettings(name: '/skills'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _canContinue() {
    return designationController.text.isNotEmpty &&
        experience != null &&
        aboutController.text.isNotEmpty;
  }

  Widget experienceField() {
    return InputDecorator(
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        labelText: "Total years of experience",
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
          value: experience,
          isExpanded: true,
          hint: const Text(
            "Total years of experience",
            style: TextStyle(color: Colors.black54),
          ),
          items: List.generate(21, (i) => "$i Years")
              .map((e) => DropdownMenuItem(
            value: e,
            child: Text(
              e,
              style: const TextStyle(color: Colors.black87),
            ),
          ))
              .toList(),
          onChanged: (value) {
            setState(() {
              experience = value!;
            });
          },
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }



}
