import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/education.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/personal_details.dart';

import '../../../../Utils/auth_user.dart';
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

  final List<String> years = [
    "Year", "2018", "2019", "2020", "2021", "2022", "2023", "2024"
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
    if (schoolController.text.trim().isEmpty) return false;
    if (startYear == null || startYear == "Year") return false;
    if (endYear == null || endYear == "Year") return false;

    return true;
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
    final authUser = AuthUser();
    final payload = _buildEducationPayload();

    print("📦 EDUCATION PAYLOAD = $payload");

    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      data: payload,
      extraQuery: {
        "for": "education",
      },
    );

    print("📥 EDUCATION RESPONSE = $response");

    if (response != null &&
        response["status"] == 1 &&
        response["response"]?["data"] != null) {

      final educationId = response["response"]["data"]["id"];

// build education map safely
      final newEducation = Map<String, dynamic>.from(payload);
      newEducation["id"] = educationId;

// ensure list exists
      widget.profileData["education"] ??= [];

      if (isEdit) {
        final index = widget.profileData["education"].indexWhere(
              (e) => e["id"].toString() == edu?['id'].toString(),
        );

        if (index != -1) {
          final updated = Map<String, dynamic>.from(newEducation);
          updated["id"] = edu?['id']; // keep same id
          widget.profileData["education"][index] = updated;
        }
      } else {
        widget.profileData["education"].add(newEducation);
      }

      final result = Map<String, dynamic>.from(payload);
      result["id"] = isEdit ? edu??['id'] : educationId;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Education(profileData: widget.profileData),
        ),
      );

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to save education")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6F4F1),
      resizeToAvoidBottomInset: false,   // ⭐ prevents pushing UI up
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

              // ---- School TextField ----
              OnboardingTextField(
                controller: schoolController,
                label: "School / College",
              ),
              const SizedBox(height: 15),

              // ---- Degree TextField ----
              OnboardingTextField(
                controller: degreeController,
                label: "Degree",
              ),
              const SizedBox(height: 14
              ),
              Row(
                children: [
                  // -------- Start Year --------
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsetsGeometry.fromSTEB(4, 0, 0, 0),
                          child: const Text(
                            "Start Year",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        OnboardingHalfDropdown(
                          value: startYear,
                          items: years,
                          onChanged: (value) {
                            setState(() => startYear = value);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // -------- End Year --------
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsetsGeometry.fromSTEB(4, 0, 0, 0),
                          child: const Text(
                            "End Year",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        OnboardingHalfDropdown(
                          value: endYear, // ✅ FIXED
                          items: years,
                          onChanged: (value) {
                            setState(() => endYear = value);
                          },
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
              Spacer(),
              FullWidthButton(
                title: "Save",
                onTap: () {
                  if (!_isFormValid()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please fill School, Start Year and End Year"),
                      ),
                    );
                    return;
                  }

                  _saveEducationAndContinue();
                },
              ),

            ],
          ),
        ),
      ),
    );
  }

}
