import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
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
      backgroundColor: Color(0xFFF6F4F1),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
        
              /// TOP BAR
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 0),
                  const Text(
                    "Hourly Rate & Availiblity",
                    style: TextStyle(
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
                                "06",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12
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
                              color: Color(0xFF4C9C2F)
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
                              color: Color(0xFF4C9C2F),
                              width: 1.5,
                            ),
                          ),
                          child: const Center(
                            child: Padding(
                              padding: EdgeInsets.all(2),
                              child: Text(
                                "04",
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF4C9C2F),
                                    fontSize: 12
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
                              widthFactor: 1.0, // progress value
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
                    )
                  ],
                ),
              ),
              const SizedBox(height: 35),

        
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

            ],
          ),
        ),
      ),
        bottomNavigationBar:    Padding(
          padding: const EdgeInsetsGeometry.fromSTEB(15, 0, 15, 20),
          child: FullWidthButton(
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
