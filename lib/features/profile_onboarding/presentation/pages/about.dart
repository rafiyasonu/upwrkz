import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/skills.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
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
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(0, 50, 0, 0),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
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

              // Section Title
              Center(
                child: const Text(
                  "Add about yourself",
                  style: TextStyle(
                    fontSize: 18,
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
              OnboardingDropdownField(
                value: experience,
                hintText: "Total years of experience",
                items: List.generate(21, (i) => "$i Years"),
                onChanged: (value) {
                  setState(() {
                    experience = value!;
                  });
                },
              ),

              const SizedBox(height: 15),

              // About Yourself Textarea
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),

            // 👇 Added Border Here
            border: Border.all(
              color: Colors.black12,
              width: 1,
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
                fontSize: 14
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
  
}
