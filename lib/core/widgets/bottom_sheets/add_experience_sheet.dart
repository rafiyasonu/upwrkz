import 'package:flutter/material.dart';
import '../../../Utils/auth_user.dart';
import '../../constants/colors.dart';
import '../../session/session.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_text_field.dart';
import '../textfields/pill_half_text_field.dart';
import '../textfields/pill_dropdown_field.dart';
import '../textfields/pill_description_field.dart';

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
  final _descriptionCtrl = TextEditingController();

  // Dropdown Values
  String? jobType = "Select";
  String? workMode = "Select";
  String? selectedRole;
  bool currentlyWorking = false;

  // Date fields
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

  final List<String> roleList = [
    "Intern",
    "Individual Contributor",
    "Lead",
    "Manager",
    "Executive",
    "Owner",
  ];

  final List<String> months = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];

  final List<String> years = [
    "Year",
    ...List.generate(2026 - 1980 + 1,
            (index) => (2026 - index).toString()),
  ];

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
          country = "Unknown";
        }
      }

      // Format dates for backend
      String fromDate = _formatDateForBackend(startMonth, startYear);
      String toDate = currentlyWorking ? "0000-00-00" : _formatDateForBackend(endMonth, endYear);

      // Prepare payload
      final payload = {
        "title": _jobTitleCtrl.text.trim(),
        "company": _companyCtrl.text.trim(),
        "city": city,
        "country": country,
        "role": selectedRole,
        "job_type": jobType == "Select" ? null : jobType,
        "work_mode": workMode == "Select" ? null : workMode,
        "frommonth": startMonth?.toLowerCase(),
        "fromyear": startYear,
        "tomonth": endMonth?.toLowerCase(),
        "toyear": endYear,
        "employment_is_working_on": currentlyWorking ? "1" : "0",
        "description": _descriptionCtrl.text.trim().isNotEmpty
            ? _descriptionCtrl.text.trim()
            : null,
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

  String _formatDateForBackend(String? month, String? year) {
    if (month == null || year == null || year.isEmpty) {
      return "0000-00-00";
    }

    int monthNumber = _monthNameToNumber(month);
    return "$year-${monthNumber.toString().padLeft(2, '0')}-01";
  }

  int _monthNameToNumber(String monthName) {
    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    int index = monthNames.indexOf(monthName);
    return index + 1;
  }

  @override
  void dispose() {
    _jobTitleCtrl.dispose();
    _companyCtrl.dispose();
    _locationCtrl.dispose();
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
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF6F4F1),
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
              'Add Experience',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),

          // Scrollable Form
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
                  _label("Job title *"),
                  const SizedBox(height: 8),
                  PillTextField(
                      controller: _jobTitleCtrl,
                      hintText: "Enter job title"
                  ),
                  const SizedBox(height: 18),

                  _label("Company name *"),
                  const SizedBox(height: 8),
                  PillTextField(
                      controller: _companyCtrl,
                      hintText: "Enter company name"
                  ),
                  const SizedBox(height: 18),

                  _label("Role"),
                  const SizedBox(height: 8),
                  PillDropdownField(
                    value: selectedRole ?? "Select",
                    options: ["Select", ...roleList],
                    onChanged: (v) {
                      if (v != "Select") {
                        setState(() => selectedRole = v);
                      }
                    },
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

                  _label("Location (City, Country)"),
                  const SizedBox(height: 8),
                  PillTextField(
                      controller: _locationCtrl,
                      hintText: "e.g., New York, USA"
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

                  // Start Date
                  _label("Start Date *"),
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

                  // End Date (only show if not currently working)
                  if (!currentlyWorking) ...[
                    _label("End Date *"),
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
                    const SizedBox(height: 6),
                  ],

                  // Currently Working Checkbox
                  Row(
                    children: [
                      Checkbox(
                        value: currentlyWorking,
                        activeColor: AppColors.primary,
                        onChanged: (v) {
                          setState(() {
                            currentlyWorking = v ?? false;
                            if (currentlyWorking) {
                              endMonth = null;
                              endYear = null;
                            }
                          });
                        },
                      ),
                      const Expanded(
                        child: Text(
                          "I am currently working here",
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Description
                  _label("Description (Optional)"),
                  const SizedBox(height: 8),
                  PillDescriptionField(
                    controller: _descriptionCtrl,
                    hintText: "Describe your responsibilities and achievements...",
                  ),

                  const SizedBox(height: 30),

                  // Save Button
                  FullWidthButton(
                    title: "Add Experience",
                    onTap: _saveExperience,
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