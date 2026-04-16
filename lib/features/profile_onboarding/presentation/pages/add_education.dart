import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/education.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/personal_details.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/onboarding_half_dropdown.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../../core/widgets/buttons/two_action_button.dart';
import '../../../../core/widgets/textfields/pill_description_field.dart';

class AddEducation extends StatefulWidget {
  final Map<String, dynamic> profileData;
  final Map<String, dynamic>? educationData; // ✅ for edit

  const AddEducation({
    super.key,
    required this.profileData,
    this.educationData,
  });

  @override
  State<AddEducation> createState() => _AddEducationState();
}

class _AddEducationState extends State<AddEducation> {
  final TextEditingController schoolController = TextEditingController();
  final TextEditingController degreeController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String? startYear;
  String? endYear;

  bool isEdit = false;
  Map<String, dynamic>? edu;

  // Validation flags
  bool _isSchoolValid = true;
  bool _isStartYearValid = true;
  bool _isEndYearValid = true;
  bool _hasSubmitted = false;

  bool isSaving = false;

  final List<String> years = [
    "Year",
    ...List.generate(2026 - 1980 + 1,
            (index) => (2026 - index).toString()),
  ];

  void _prefillEducation(Map<String, dynamic> edu) {
    schoolController.text = edu['school'] ?? '';
    degreeController.text = edu['degree'] ?? '';
    areaController.text = edu['area_of_study'] ?? '';
    descriptionController.text = edu['description'] ?? '';

    startYear = edu['from_year']?.toString() ?? "Year";
    endYear = edu['end_year']?.toString() ?? "Year";
  }

  bool _isFormValid() {
    setState(() {
      _isSchoolValid = schoolController.text.trim().isNotEmpty;
      _isStartYearValid = startYear != null && startYear != "Year";
      _isEndYearValid = endYear != null && endYear != "Year";
    });

    return _isSchoolValid && _isStartYearValid && _isEndYearValid;
  }

  void _validateField(String field) {
    if (!_hasSubmitted) return;

    setState(() {
      switch (field) {
        case 'school':
          _isSchoolValid = schoolController.text.trim().isNotEmpty;
          break;
        case 'startYear':
          _isStartYearValid = startYear != null && startYear != "Year";
          break;
        case 'endYear':
          _isEndYearValid = endYear != null && endYear != "Year";
          break;
      }
    });
  }

  @override
  void initState() {
    super.initState();

    edu = widget.educationData;
    isEdit = edu != null;

    startYear = "Year";
    endYear = "Year";

    if (isEdit) {
      _prefillEducation(edu!);
    }
  }

  Map<String, dynamic> _buildEducationPayload() {
    final payload = <String, dynamic>{
      "school": schoolController.text.trim(),
      "degree": degreeController.text.trim(),
      "area_of_study": areaController.text.trim(),
      "description": descriptionController.text.trim(),
      "from_year": startYear != "Year" ? startYear : null,
      "end_year": endYear != "Year" ? endYear : null,
    };

    if (isEdit && edu?['id'] != null) {
      payload["id"] = edu!['id'].toString();
    }

    payload.removeWhere((k, v) => v == null || v == "");

    return payload;
  }

  Future<void> _saveEducationAndContinue() async {
    if (isSaving) return; // 🚫 prevent double tap

    setState(() {
      _hasSubmitted = true;
    });

    if (!_isFormValid()) return;

    setState(() {
      isSaving = true; // 🔄 start loader
    });

    final authUser = AuthUser();
    final payload = _buildEducationPayload();

    try {
      final response = await authUser.callApi(
        method: "POST",
        api: "/user/save_profile",
        data: payload,
        extraQuery: {
          "for": "education",
        },
      );

      if (response != null &&
          response["status"] == 1 &&
          response["response"]?["data"] != null) {

        final educationId = response["response"]["data"]["id"];

        final newEducation = Map<String, dynamic>.from(payload);
        newEducation["id"] = educationId;

        widget.profileData["education"] ??= [];

        if (isEdit) {
          final index = widget.profileData["education"].indexWhere(
                (e) => e["id"].toString() == edu?['id'].toString(),
          );

          if (index != -1) {
            final updated = Map<String, dynamic>.from(newEducation);
            updated["id"] = edu?['id'];
            widget.profileData["education"][index] = updated;
          }
        } else {
          widget.profileData["education"].add(newEducation);
        }

        Navigator.push(
          context,
          smoothRoute(Education(profileData: widget.profileData)),
        );

      } else {
        throw Exception("API failed");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to save education"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false; // 🔄 stop loader
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F4F1),
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Padding(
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
                  Text(
                    isEdit ? "Edit Education" : "Add Education",
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ---- School TextField with validation ----
              OnboardingTextField(
                controller: schoolController,
                label: "School / College",
                isError: _hasSubmitted && !_isSchoolValid,
                onChanged: (value) => _validateField('school'),
              ),
              const SizedBox(height: 15),

              // ---- Degree TextField (Optional) ----
              OnboardingTextField(
                controller: degreeController,
                label: "Degree",
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  // -------- Start Year with validation --------
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 4),
                          child: Text(
                            "Start Year",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: (_hasSubmitted && !_isStartYearValid)
                                  ? Colors.red
                                  : Colors.black87,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        OnboardingHalfDropdown(
                          value: startYear,
                          items: years,
                          onChanged: (value) {
                            setState(() => startYear = value);
                            _validateField('startYear');
                          },
                          isError: _hasSubmitted && !_isStartYearValid,
                          height: 48,
                          borderRadius: 13,
                          borderColor: Colors.black12,
                          iconColor: Colors.grey,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // -------- End Year with validation --------
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 4),
                          child: Text(
                            "End Year",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: (_hasSubmitted && !_isEndYearValid)
                                  ? Colors.red
                                  : Colors.black87,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        OnboardingHalfDropdown(
                          value: endYear,
                          items: years,
                          onChanged: (value) {
                            setState(() => endYear = value);
                            _validateField('endYear');
                          },
                          isError: _hasSubmitted && !_isEndYearValid,
                          height: 48,
                          borderRadius: 13,
                          borderColor: Colors.black12,
                          iconColor: Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              OnboardingTextField(
                controller: areaController,
                label: "Area of study (Optional)",
              ),
              const SizedBox(height: 15),

              PillDescriptionField(
                controller: descriptionController,
                hintText: "Description (Optional)",
              ),
              const Spacer(),

              FullWidthButton(
                title: isSaving ? "Saving..." : "Save",
                onTap: isSaving ? null : _saveEducationAndContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}