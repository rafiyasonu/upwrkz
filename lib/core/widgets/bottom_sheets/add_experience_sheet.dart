import 'package:flutter/material.dart';
import '../../../Utils/auth_user.dart'; // 👈 ADD THIS IMPORT
import '../../constants/colors.dart';
import '../../session/session.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_text_field.dart';
import '../textfields/pill_half_text_field.dart';
import '../textfields/pill_dropdown_field.dart';

class AddExperienceSheet extends StatefulWidget {
  const AddExperienceSheet({Key? key}) : super(key: key);

  @override
  State<AddExperienceSheet> createState() => _AddExperienceSheetState();
}

class _AddExperienceSheetState extends State<AddExperienceSheet> {
  // Text Controllers
  final _jobTitleCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  // Dropdown Values
  String? jobType = "Select";
  String? workMode = "Select";
  String? startMonth;
  String? startYear;
  String? endMonth;
  String? endYear;

  // Dropdown Lists
  final List<String> jobTypes = [
    "Select",
    "Full time",
    "Part time",
    "Contract",
    "Internship",
    "Freelance",
  ];

  final List<String> workModes = [
    "Select",
    "Remote",
    "Work From Office",
    "Hybrid",
  ];

  final List<String> months = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];

  final List<String> years = List.generate(30, (i) => "${2025 - i}");

  // 👈 ADD THIS METHOD - SAME AS AddEducationSheet
  Future<void> _saveExperience() async {
    final authUser = AuthUser();

    // Validate required fields
    if (_jobTitleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter job title"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_companyCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter company name"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Split location into city and country if needed
      String? city;
      String? country;

      if (_locationCtrl.text.trim().isNotEmpty) {
        final locationParts = _locationCtrl.text.trim().split(',');
        if (locationParts.length >= 2) {
          city = locationParts[0].trim();
          country = locationParts[1].trim();
        } else {
          city = _locationCtrl.text.trim();
          // You might want to add a country dropdown instead
          country = "Unknown"; // Or make this a required field
        }
      }

      // Use the field names that the backend expects
      final payload = {
        "title": _jobTitleCtrl.text.trim(),           // Changed from employment_title
        "company": _companyCtrl.text.trim(),          // Changed from employment_company
        "city": city,                                  // New field
        "country": country,                            // New field
        "role": _jobTitleCtrl.text.trim(),             // New field - might be same as title
        "job_type": jobType == "Select" ? null : jobType,
        "work_mode": workMode == "Select" ? null : workMode,
        "frommonth": startMonth,                       // Changed from employment_from_month
        "fromyear": startYear,                          // Changed from employment_from_year
        "tomonth": endMonth,                            // Changed from employment_to_month
        "toyear": endYear,                               // Changed from employment_to_year
        "is_working": endMonth == null && endYear == null ? "1" : "0", // Changed from employment_is_working_on
      };

      // Remove null/empty values
      payload.removeWhere((k, v) => v == null || v == "");

      debugPrint('📤 Sending experience data: $payload');

      final response = await authUser.callApi(
        method: "POST",
        api: "/user/save_profile",
        data: payload,
        extraQuery: {
          "for": "employment",
          "originatesoft_lang": "en",
          "member_id": userSession.memberId,
        },
      );

      // Close loading dialog
      if (context.mounted) Navigator.pop(context);

      debugPrint('📥 Response: $response');

      if (response != null && response["status"] == 1) {
        // Success - close the bottom sheet and signal refresh
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Experience added successfully"),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        // Show error with specific messages
        if (mounted) {
          String errorMessage = response?["message"] ?? "Failed to save experience";

          // If there are field-specific errors, show them
          if (response?["response"]?["errors"] != null) {
            final errors = response["response"]["errors"] as List;
            if (errors.isNotEmpty) {
              errorMessage = errors.map((e) => e["message"]).join("\n");
            }
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Close loading dialog
      if (context.mounted) Navigator.pop(context);

      debugPrint("❌ Error saving experience: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _jobTitleCtrl.dispose();
    _companyCtrl.dispose();
    _locationCtrl.dispose();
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
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF6F4F1),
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
              'Add Experience',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),

          // ----------- SCROLLABLE FORM ----------
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label("Job title"),
                  const SizedBox(height: 8),
                  PillTextField(
                      controller: _jobTitleCtrl,
                      hintText: "Job title"
                  ),
                  const SizedBox(height: 18),

                  _label("Company name"),
                  const SizedBox(height: 8),
                  PillTextField(
                      controller: _companyCtrl,
                      hintText: "Company name"
                  ),
                  const SizedBox(height: 18),

                  _label("Job type"),
                  const SizedBox(height: 8),
                  PillDropdownField(
                    value: jobType,
                    options: jobTypes,
                    onChanged: (v) => setState(() => jobType = v),
                  ),
                  const SizedBox(height: 18),

                  _label("Location"),
                  const SizedBox(height: 8),
                  PillTextField(
                      controller: _locationCtrl,
                      hintText: "Location"
                  ),
                  const SizedBox(height: 18),

                  _label("Work mode"),
                  const SizedBox(height: 8),
                  PillDropdownField(
                    value: workMode,
                    options: workModes,
                    onChanged: (v) => setState(() => workMode = v),
                  ),
                  const SizedBox(height: 18),

                  // -------- START DATE --------
                  _label("Start Date"),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: PillHalfTextField(
                          value: startMonth,
                          hintText: "Month",
                          items: months,
                          onChanged: (v) => setState(() => startMonth = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PillHalfTextField(
                          value: startYear,
                          hintText: "Year",
                          items: years,
                          onChanged: (v) => setState(() => startYear = v),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // -------- END DATE --------
                  _label("End Date"),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: PillHalfTextField(
                          value: endMonth,
                          hintText: "Month",
                          items: months,
                          onChanged: (v) => setState(() => endMonth = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PillHalfTextField(
                          value: endYear,
                          hintText: "Year",
                          items: years,
                          onChanged: (v) => setState(() => endYear = v),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // ------------ SAVE BTN -------------
                  FullWidthButton(
                    title: "Add Experience",
                    onTap: _saveExperience, // 👈 CHANGE THIS - NOW CALLS API DIRECTLY
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}