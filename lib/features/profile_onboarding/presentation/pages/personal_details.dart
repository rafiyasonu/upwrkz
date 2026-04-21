import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:upwrkz/core/localization/t.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/routes/smooth_route.dart';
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

  // Validation flags
  bool _hasSubmitted = false;
  bool _isAmountValid = true;
  bool _isAvailabilityValid = true;
  bool _isDateValid = true;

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
        dobController.text = DateFormat('dd MMM yyyy').format(pickedDate);
        if (_hasSubmitted) {
          _isDateValid = true;
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadAvailabilityOptions();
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

  bool _isFormValid() {
    setState(() {
      _isAmountValid = amountController.text.trim().isNotEmpty;

      if (availabilityStatus == AvailabilityStatus.available) {
        _isAvailabilityValid = selectedAvailabilityName != null &&
            selectedAvailabilityName!.isNotEmpty;
        _isDateValid = true; // Date not needed for available status
      } else {
        _isAvailabilityValid = true; // Availability not needed for not available
        _isDateValid = selectedAvailableDate != null;
      }
    });

    if (availabilityStatus == AvailabilityStatus.available) {
      return _isAmountValid && _isAvailabilityValid;
    } else {
      return _isAmountValid && _isDateValid;
    }
  }

  void _validateField(String field) {
    if (!_hasSubmitted) return;

    setState(() {
      switch (field) {
        case 'amount':
          _isAmountValid = amountController.text.trim().isNotEmpty;
          break;
        case 'availability':
          _isAvailabilityValid = selectedAvailabilityName != null &&
              selectedAvailabilityName!.isNotEmpty;
          break;
        case 'date':
          _isDateValid = selectedAvailableDate != null;
          break;
      }
    });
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
                  Text(
                    t('hourly_rate_availability', fallback: "Hourly Rate & Availiblity"),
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

              Text(
                t('hourly_rate', fallback: "Hourly Rate"),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              OnboardingTextField(
                controller: amountController,
                label: t('amount', fallback: "Amount"),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                isError: _hasSubmitted && !_isAmountValid,
                onChanged: (value) => _validateField('amount'),
              ),

              const SizedBox(height: 15),
              Text(
                t('availability_status', fallback: "Availability Status"),
                style: const TextStyle(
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
                          if (_hasSubmitted) {
                            _isAvailabilityValid = false;
                            _isDateValid = true;
                          }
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
                                if (_hasSubmitted) {
                                  _isAvailabilityValid = false;
                                  _isDateValid = true;
                                }
                              });
                            },
                          ),
                          Text(t('available', fallback: "Available")),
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
                          selectedAvailableDate = null;
                          if (_hasSubmitted) {
                            _isAvailabilityValid = true;
                            _isDateValid = false;
                          }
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
                                if (_hasSubmitted) {
                                  _isAvailabilityValid = true;
                                  _isDateValid = false;
                                }
                              });
                            },
                          ),
                          Text(t('not_available', fallback: "Not available")),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (availabilityStatus == AvailabilityStatus.available) ...[
                Text(
                  t('availability_per_week', fallback: "Availability Per Week"),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                OnboardingDropdownField(
                  value: selectedAvailabilityName,
                  hintText: t('select_hours', fallback: "Select Hours"),
                  items: availabilityOptions.map((e) => e["name"]!).toList(),
                  isError: _hasSubmitted && !_isAvailabilityValid,
                  onChanged: (value) {
                    final selected = availabilityOptions.firstWhere(
                          (e) => e["name"] == value,
                    );

                    setState(() {
                      selectedAvailabilityName = selected["name"];
                      selectedAvailabilityKey = selected["key"];
                      if (_hasSubmitted) {
                        _isAvailabilityValid = true;
                      }
                    });
                  },
                ),
              ],

              if (availabilityStatus == AvailabilityStatus.notAvailable) ...[
                Text(
                  t('when_will_you_be_available', fallback: "When will you be available?"),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                DateSelectField(
                  controller: dobController,
                  hint: t('select_date', fallback: "Select Date"),
                  isError: _hasSubmitted && !_isDateValid,
                  onTap: () {
                    _selectDate(context);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(15, 0, 15, 20),
        child: FullWidthButton(
          title: t('submit_profile', fallback: "Submit Profile"),
          onTap: () async {
            setState(() {
              _hasSubmitted = true;
            });

            if (!_isFormValid()) {
              // Just return without showing any error message
              return;
            }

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
                smoothRoute(EditProfile()),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t('failed_to_save_profile_details', fallback: "Failed to save profile details"))),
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
  final bool isError;

  const DateSelectField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onTap,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: TextField(
          controller: controller,
          style: const TextStyle(
            color: Colors.grey,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: isError ? Colors.red : Colors.grey,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide(
                color: isError ? Colors.red : Colors.black12,
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide(
                color: isError ? Colors.red : Colors.black12,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide(
                color: isError ? Colors.red : Colors.black12,
                width: 1.5,
              ),
            ),
            suffixIcon: Icon(
              Icons.calendar_today,
              size: 18,
              color: isError ? Colors.red : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}