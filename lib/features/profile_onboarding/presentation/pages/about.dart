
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
      designationError == null && aboutError == null;

  final TextEditingController designationController = TextEditingController();
  final TextEditingController aboutController = TextEditingController();
  final AuthUser authUser = AuthUser();
  bool isLoading = false;

  String? designationError;
  String? aboutError;

  void _validateForm() {
    setState(() {
      // DESIGNATION
      if (designationController.text.trim().isEmpty) {
        designationError = "Designation is required";
      } else {
        designationError = null;
      }

      // ABOUT
      if (aboutController.text.trim().isEmpty) {
        aboutError = "About field is required";
      } else {
        aboutError = null;
      }
    });
  }

  Future<void> _saveBasicInfo() async {
    _validateForm();

    if (!isFormValid) return;

    setState(() => isLoading = true);

    final body = {
      "heading": designationController.text.trim(),
      "overview": aboutController.text.trim(),
    };

    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      data: body,
      extraQuery: {"for": "basic"},
    );

    if (response != null &&
        response["status"] == 1 &&
        response["response"]?["data"]?["status"] == 1) {

      final updatedProfileData = {
        ...widget.profileData,
        "heading": body["heading"],
        "overview": body["overview"],
      };

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Skills(profileData: updatedProfileData),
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

    designationController.addListener(_validateForm);
    aboutController.addListener(_validateForm);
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
                      "2",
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
                        color: Colors.blueGrey,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        "4",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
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
                isError: designationError != null,
                errorText: designationError,
                onChanged: (_) => _validateForm(),
              ),
              const SizedBox(height: 15),

              // About Yourself Textarea
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: aboutError != null ? Colors.red : Colors.black12,
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      controller: aboutController,
                      maxLines: 4,
                      onChanged: (_) => _validateForm(),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "Write about yourself",
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ),
                  ),

                  if (aboutError != null) ...[
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text(
                        aboutError!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 30),

              FullWidthButton(
                title: isLoading ? "Saving..." : "Next",
                onTap: (!isFormValid || isLoading)
                    ? null
                    : _saveBasicInfo,
              ),

            ],
          ),
        ),
      ),
    );
  }
  
}
