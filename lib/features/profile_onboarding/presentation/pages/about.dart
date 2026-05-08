import 'package:flutter/material.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/skills.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';

class About extends StatefulWidget {
  final Map<String, dynamic> profileData;
  const About({super.key, required this.profileData});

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

  bool isDesignationEmpty = false;
  bool isAboutEmpty = false;
  bool _hasSubmitted = false; // Track if user has attempted to submit

  void _validateForm() {
    // This method now only checks form validity without setting error state
    // Error state is only shown after submission attempt
  }

  void _showErrors() {
    setState(() {
      isDesignationEmpty = designationController.text.trim().isEmpty;
      isAboutEmpty = aboutController.text.trim().isEmpty;
    });
  }

  Future<void> _saveBasicInfo() async {
    setState(() {
      _hasSubmitted = true;
      isDesignationEmpty = designationController.text.trim().isEmpty;
      isAboutEmpty = aboutController.text.trim().isEmpty;
    });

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

      await Navigator.push(
        context,
        smoothRoute(Skills(profileData: updatedProfileData)),
      );
      setState(() => isLoading = false);
    } else {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'failed_to_save_basic_info',
              fallback: "Failed to save basic info",
            ),
          ),
        ),
      );
    }

 
  }

  @override
  void initState() {
    super.initState();

    // Remove listeners that were calling _validateForm
    // designationController.addListener(_validateForm);
    // aboutController.addListener(_validateForm);
  }

  @override
  void dispose() {
    designationController.dispose();
    aboutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4F1),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            /// 1. Scrollable Content Area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
                child: Column(
                  children: [
                    /// TOP BAR
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 0),
                        Text(
                          t('about_yourself', fallback: "About Yourself"),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),

                    /// STEP INDICATOR
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              /// 01 CIRCLE
                              Container(
                                height: 28,
                                width: 28,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF4C9C2F),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(2),
                                    child: Text(
                                      "02",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              const Text(
                                "/",
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF4C9C2F),
                                ),
                              ),

                              const SizedBox(width: 8),

                              /// 04 CIRCLE
                              Container(
                                height: 28,
                                width: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF4C9C2F),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(2),
                                    child: Text(
                                      "06",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF4C9C2F),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          /// PROGRESS BAR
                          ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: SizedBox(
                              height: 5,
                              child: Stack(
                                children: [
                                  /// Background
                                  Container(
                                    width: double.infinity,
                                    color: Colors.grey.shade300,
                                  ),

                                  /// Gradient Progress
                                  FractionallySizedBox(
                                    widthFactor: 0.34, // progress value
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xFF255812),
                                            Color(0xFF4FBE27),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 35),

                    OnboardingTextField(
                      controller: designationController,
                      label: t('your_designation', fallback: "Your Designation"),
                      isError: isDesignationEmpty && _hasSubmitted,
                      onChanged: (_) {
                        // Only clear error state when user types, don't show errors while typing
                        if (_hasSubmitted) {
                          setState(() {
                            isDesignationEmpty = false;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 15),

                    // About Yourself Textarea
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: (isAboutEmpty && _hasSubmitted)
                                  ? Colors.red
                                  : Colors.black12,
                              width: 1,
                            ),
                          ),
                          child: TextField(
                            controller: aboutController,
                            maxLines: 3,
                            cursorHeight: 18,
                            cursorColor: Colors.grey,
                            magnifierConfiguration: TextMagnifierConfiguration.disabled,
                            textCapitalization: TextCapitalization.sentences,
                            onChanged: (_) {
                              // Only clear error state when user types, don't show errors while typing
                              if (_hasSubmitted) {
                                setState(() {
                                  isAboutEmpty = false;
                                });
                              }
                            },
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: t(
                                'write_about_yourself',
                                fallback: "Write about yourself",
                              ),
                              hintStyle: const TextStyle(
                                color: Colors.black54,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),

            /// 2. Fixed Button Area (Pushed up by keyboard)
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 20),
              child: FullWidthButton(
                title: t('continue', fallback: "Continue"),
                isLoading: isLoading,
                onTap: _saveBasicInfo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
