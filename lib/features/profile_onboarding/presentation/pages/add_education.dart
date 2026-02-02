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
      backgroundColor: AppColors.backgroundColor,
      resizeToAvoidBottomInset: false,   // ⭐ prevents pushing UI up
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context); // ← Go back
                    },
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
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          6,
                          0,
                          0,
                          0,
                        ),
                        child: Icon(
                          Icons.arrow_back_ios,
                          size: 18, // optional: reduce size so it fits nicely
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PersonalDetails(profileData: widget.profileData),
                        ),
                      );
                    },
                    child: Text(
                      "Skip",
                      style: TextStyle(
                          fontSize: 14,
                          // fontWeight: FontWeight.bold,
                          color: Colors.black87
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(0, 20, 0, 0),
                child: Row(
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
              ),

              // Section Title
              Center(
                child: const Text(
                  "Add your education",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 25),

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
                title: "Next",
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
