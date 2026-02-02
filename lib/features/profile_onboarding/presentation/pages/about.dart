import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/skills.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';

class About extends StatefulWidget {
  final Map<String, dynamic> profileData;
  const About({super.key,  required this.profileData,});

  @override
  State<About> createState() => _AboutState();
}

class _AboutState extends State<About> {
  bool get isFormValid =>
      designationController.text.trim().isNotEmpty &&
          aboutController.text.trim().isNotEmpty;
  final TextEditingController designationController = TextEditingController();
  final TextEditingController aboutController = TextEditingController();
  final AuthUser authUser = AuthUser();
  bool isLoading = false;

  Future<void> _saveBasicInfo() async {
    if (designationController.text.trim().isEmpty ||
        aboutController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    final body = {
      "heading": designationController.text.trim(),
      "overview": aboutController.text.trim(),
    };

    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      data: body,
      extraQuery: {
        "for": "basic",
      },
    );

    debugPrint("📥 BASIC INFO RESPONSE => $response");

    if (response != null &&
        response["status"] == 1 &&
        response["response"]?["data"]?["status"] == 1) {

      /// Merge data for next steps
      final updatedProfileData = {
        ...widget.profileData,
        "heading": body["heading"],
        "overview": body["overview"],
      };

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Skills(profileData: updatedProfileData),
          settings: const RouteSettings(name: '/skills'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to save basic info")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  void initState() {
    super.initState();

    designationController.addListener(() {
      setState(() {});
    });

    aboutController.addListener(() {
      setState(() {});
    });
  }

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
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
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
                        padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 0, 0),
                        child: Icon(Icons.arrow_back_ios, size: 18, color: Colors.black),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 50),
              // Top Step Indicator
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
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text("/", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Text("4", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),

              const SizedBox(height: 5),
              const Center(
                child: Text(
                  "Add about yourself",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),

              const SizedBox(height: 20),

              // Designation Field
              OnboardingTextField(
                controller: designationController,
                label: "Your Designation",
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

              FullWidthButton(
                title: isLoading ? "Saving..." : "Next",
                onTap: (!isFormValid || isLoading)
                    ? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Please fill all fields to continue"),
                    ),
                  );
                }
                    : () {
                  _saveBasicInfo();
                },
              ),

            ],
          ),
        ),
      ),
    );
  }
  
}
