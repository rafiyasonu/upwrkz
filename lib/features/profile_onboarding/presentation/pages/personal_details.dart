import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:upwrkz/features/profile/presentation/pages/profile.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/skills.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../../core/widgets/textfields/onboarding_half_dropdown.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';

import 'package:intl/intl.dart';

import '../../../profile/presentation/pages/edit_profile.dart';
import '../../../../Utils/auth_user.dart'; // REQUIRED for file upload

enum AvailabilityStatus { available, notAvailable }

class PersonalDetails extends StatefulWidget {
  final Map<String, dynamic> profileData;
  PersonalDetails({super.key, required this.profileData});

  @override
  State<PersonalDetails> createState() => _PersonalDetailsState();
}

class _PersonalDetailsState extends State<PersonalDetails> {
  AvailabilityStatus availabilityStatus = AvailabilityStatus.available;
  final TextEditingController amountController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController dobController = TextEditingController();

  final AuthUser _authUser = AuthUser();

  String? selectedAvailabilityKey; // FullTime / PartTime / NotSure
  List<Map<String, String>> availabilityOptions = [];
  String? selectedAvailabilityName; // UI value
  DateTime? selectedAvailableDate;

  // Language
  // String? selectedLanguageId;
  // String? selectedLanguageName;
  //
  // String? selectedLanguageLevelId;
  // String? selectedLanguageLevelName;
  //
  // List<Map<String, String>> languageOptions = [];
  // List<Map<String, String>> languageLevelOptions = [];

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );

    if (pickedDate != null) {
      setState(() {
        selectedAvailableDate = pickedDate;

        // UI display only
        dobController.text = DateFormat('dd MMM yyyy').format(pickedDate);
      });
    }
  }
  // Future<void> _loadLanguageOptions() async {
  //   final res = await _authUser.callApi(
  //     method: "GET",
  //     api: "/user/details",
  //   );
  //
  //   if (res != null && res["status"] == 1) {
  //     final options = res["response"]["options"];
  //
  //     // Languages
  //     languageOptions = (options["all_language"] as List)
  //         .map<Map<String, String>>((e) => {
  //       "id": e["language_id"].toString(),
  //       "name": e["language_name"].toString(),
  //     })
  //         .toList();
  //
  //     // Language levels
  //     languageLevelOptions = (options["language_preference"] as List)
  //         .map<Map<String, String>>((e) => {
  //       "id": e["language_preference_id"].toString(),
  //       "name": e["language_preference_name"].toString(),
  //     })
  //         .toList();
  //
  //     setState(() {});
  //   }
  // }

  // void _prefillLanguage() {
  //   final langs = widget.profileData["language"];
  //   if (langs == null || langs.isEmpty) return;
  //
  //   final lang = langs.first;
  //
  //   selectedLanguageName = lang["language_name"];
  //   selectedLanguageLevelName = lang["language_preference_name"];
  // }

  @override
  void initState() {
    super.initState();
    _loadAvailabilityOptions();
    // _loadLanguageOptions();
    // _prefillLanguage();
  }

  Future<void> _loadAvailabilityOptions() async {
    final res = await _authUser.callApi(
      method: "GET",
      api: "/project/postproject_option",
    );

    if (res != null &&
        res["status"] == 1 &&
        res["response"]?["data"]?["all_projectDurationTime"] != null) {

      final map = res["response"]["data"]["all_projectDurationTime"] as Map;

      availabilityOptions = map.entries.map<Map<String, String>>((e) {
        return {
          "key": e.key.toString(), // FullTime / PartTime / NotSure
          "name": e.value["name"].toString(),
        };
      }).toList();

      setState(() {});
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back Button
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
                      child: Icon(
                        Icons.arrow_back_ios,
                        size: 18,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),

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
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  "/",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    "4",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Center(
              child: Text(
                "Add more details",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),

            const SizedBox(height: 20),

            // const Text(
            //   "Language",
            //   style: TextStyle(
            //     fontWeight: FontWeight.w600,
            //     color: Colors.black87,
            //     fontSize: 13,
            //   ),
            // ),
            //
            // const SizedBox(height: 8),
            // Row(
            //   children: [
            //     Expanded(
            //       child: OnboardingHalfDropdown(
            //         value: selectedLanguageName,
            //         items: languageOptions.map((e) => e["name"]!).toList(),
            //         onChanged: (value) {
            //           final selected = languageOptions.firstWhere(
            //                 (e) => e["name"] == value,
            //           );
            //
            //           setState(() {
            //             selectedLanguageName = selected["name"];
            //             selectedLanguageId = selected["id"];
            //           });
            //         },
            //       ),
            //     ),
            //     const SizedBox(width: 8),
            //     Expanded(
            //       child: OnboardingHalfDropdown(
            //         value: selectedLanguageLevelName,
            //         items: languageLevelOptions.map((e) => e["name"]!).toList(),
            //         onChanged: (value) {
            //           final selected = languageLevelOptions.firstWhere(
            //                 (e) => e["name"] == value,
            //           );
            //
            //           setState(() {
            //             selectedLanguageLevelName = selected["name"];
            //             selectedLanguageLevelId = selected["id"];
            //           });
            //         },
            //       ),
            //     ),
            //   ],
            // ),
            //
            // const SizedBox(height: 15),

            const Text(
              "Hourly Rate",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            OnboardingTextField(
              controller: amountController,
              label: "Amount",
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
            ),

            const SizedBox(height: 15),
            const Text(
              "Availability Status",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      availabilityStatus = AvailabilityStatus.available;
                      selectedAvailabilityName = null;
                      selectedAvailabilityKey = null;
                    });
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<AvailabilityStatus>(
                        value: AvailabilityStatus.available,
                        groupValue: availabilityStatus,
                        activeColor: AppColors.primary,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        onChanged: (value) {
                          setState(() {
                            availabilityStatus = value!;
                          });
                        },
                      ),
                      const Text("Available"),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      availabilityStatus = AvailabilityStatus.notAvailable;
                      selectedAvailabilityName = null;
                      selectedAvailabilityKey = null;
                      dobController.clear();
                    });
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<AvailabilityStatus>(
                        value: AvailabilityStatus.notAvailable,
                        groupValue: availabilityStatus,
                        activeColor: AppColors.primary,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        onChanged: (value) {
                          setState(() {
                            availabilityStatus = value!;
                          });
                        },
                      ),
                      const Text("Not available"),
                    ],
                  ),
                ),
              ),
            ],
          ),
            const SizedBox(height: 10),
          if (availabilityStatus == AvailabilityStatus.available) ...[
              const Text(
                "Availability Per Week",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
            OnboardingDropdownField(
              value: selectedAvailabilityName,
              hintText: "Select Hours",
              items: availabilityOptions.map((e) => e["name"]!).toList(),
              onChanged: (value) {
                final selected = availabilityOptions.firstWhere(
                      (e) => e["name"] == value,
                );

                setState(() {
                  selectedAvailabilityName = selected["name"];
                  selectedAvailabilityKey = selected["key"]; // ✅ THIS WAS MISSING
                });
              },
            ),
          ],

            if (availabilityStatus == AvailabilityStatus.notAvailable) ...[
              const Text(
                "When will you be available?",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              DateSelectField(
                controller: dobController,
                hint: "Select Date",
                onTap: () {
                  _selectDate(context);
                },
              ),
            ],

            const SizedBox(height: 30),

            FullWidthButton(
              title: "Submit Profile",
              onTap: () async {

                // -------- SAVE LANGUAGE --------
                // if (selectedLanguageId != null && selectedLanguageLevelId != null) {
                //   final langResponse = await _authUser.callApi(
                //     method: "POST",
                //     api: "/user/save_profile",
                //     extraQuery: {
                //       "for": "language",
                //     },
                //     data: {
                //       "language": selectedLanguageId,
                //       "language_preference": selectedLanguageLevelId,
                //     },
                //   );
                //
                //   if (langResponse == null || langResponse["status"] != 1) {
                //     ScaffoldMessenger.of(context).showSnackBar(
                //       const SnackBar(content: Text("Failed to save language")),
                //     );
                //     return;
                //   }
                //
                //   // Save to profileData for next screen
                //   widget.profileData["language"] ??= [];
                //   widget.profileData["language"].add({
                //     "id": langResponse["response"]["data"]["id"],
                //     "language": selectedLanguageName,
                //     "level": selectedLanguageLevelName,
                //   });
                // }

                final Map<String, dynamic> payload = {};

// Hourly
                payload["hourly"] = amountController.text.trim();

// Availability
                if (availabilityStatus == AvailabilityStatus.available) {
                  payload.addAll({
                    "is_available": "1",
                    "available_per_week": selectedAvailabilityKey ?? "NotSure",
                  });
                } else {
                  payload.addAll({
                    "is_available": "0",
                    "available_per_week": "",
                    "not_available_until":
                    DateFormat('yyyy-MM-dd').format(selectedAvailableDate!),
                  });
                }

                final response = await _authUser.callApi(
                  method: "POST",
                  api: "/user/save_profile",
                  extraQuery: {
                    "for": "hourly_rate",
                  },
                  data: payload,
                );

                print("📥 FINAL RESPONSE = $response");

                if (response != null && response["status"] == 1) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfile(),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Failed to save profile details")),
                  );
                }

              },
            ),
          ],
        ),
      ),
    );
  }
}

class DateSelectField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onTap;

  const DateSelectField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: TextField(
          controller: controller,
          style: const TextStyle(
            color: Colors.grey, // ✅ selected date text color
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Colors.grey, // ✅ hint color
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            suffixIcon: const Icon(
              Icons.calendar_today,
              size: 18,
              color: Colors.grey, // ✅ icon color
            ),
          ),
        ),
      ),
    );
  }
}
