import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/experience.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../../core/widgets/textfields/onboarding_half_dropdown.dart';
import '../../../../core/widgets/textfields/onboarding_textfield.dart';
import '../../../../core/widgets/textfields/pill_description_field.dart';
import '../../../authentication/services/country_service.dart';

class AddExperience extends StatefulWidget {
  final Map<String, dynamic> profileData;
  final Map<String, dynamic>? experienceData; // ✅ ADD

  const AddExperience({
    super.key,
    required this.profileData,
    this.experienceData, // ✅ ADD
  });

  @override
  State<AddExperience> createState() => _AddExperienceState();
}

class _AddExperienceState extends State<AddExperience> {
  final TextEditingController jobtitleController = TextEditingController();
  final TextEditingController companynameController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController selectedCountryController =
      TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  bool isCountryLoading = true;
  final FocusNode countryFocusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _countryOverlayEntry;
  List<Map<String, dynamic>> filteredCountries = [];
  List<Map<String, dynamic>> countryList = [];
  Map<String, dynamic>? selectedCountry;
  bool currentlyWorking = false;
  bool isEdit = false;
  Map<String, dynamic>? exp;
  bool _hasSubmitted = false; // Track if user has attempted to submit

  String? jobTitleError;
  String? companyError;
  String? countryError;
  String? cityError;
  String? roleError;
  String? startDateError;
  String? endDateError;

  bool isSaving = false;

  String _monthToNumber(String month) {
    const map = {
      "Jan": "01",
      "Feb": "02",
      "Mar": "03",
      "Apr": "04",
      "May": "05",
      "Jun": "06",
      "Jul": "07",
      "Aug": "08",
      "Sep": "09",
      "Oct": "10",
      "Nov": "11",
      "Dec": "12",
    };
    return map[month] ?? "01";
  }

  String? selectedRole;

  List<String> role = [
    t('intern', fallback: "Intern"),
    t('individual_contributor', fallback: "Individual Contributor"),
    t('lead', fallback: "Lead"),
    t('manager', fallback: "Manager"),
    t('executive', fallback: "Executive"),
    t('owner', fallback: "Owner"),
  ];

  String? startMonth;
  String? startYear;
  String? endMonth;
  String? endYear;

  final List<String> months = [
    "Month",
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];

  final List<String> years = [
    "Year",
    ...List.generate(2026 - 1980 + 1, (index) => (2026 - index).toString()),
  ];

  Map<String, dynamic> _buildExperiencePayload() {
    return {
      "country": selectedCountryController.text.trim(),
      "company": companynameController.text.trim(),
      "city": locationController.text.trim(),
      "title": jobtitleController.text.trim(),
      "role": selectedRole ?? "",
      "frommonth": startMonth != null && startMonth != "Month"
          ? _monthToNumber(startMonth!)
          : null,
      "fromyear": startYear != "Year" ? startYear : null,
      "employment_is_working_on": currentlyWorking ? "1" : "0",
      if (!currentlyWorking)
        "tomonth": endMonth != null && endMonth != "Month"
            ? _monthToNumber(endMonth!)
            : null,
      if (!currentlyWorking) "toyear": endYear != "Year" ? endYear : null,
      "description": descriptionController.text.trim(),
    }..removeWhere((key, value) => value == null || value == "");
  }

  Future<void> _saveExperienceAndContinue() async {
    if (isSaving) return; // 🚫 prevent double tap

    setState(() {
      _hasSubmitted = true;
      _validateForm();
    });

    if (!isFormValid) return;

    setState(() {
      isSaving = true; // 🔄 start loading
    });

    final authUser = AuthUser();
    final payload = _buildExperiencePayload();

    try {
      final response = await authUser.callApi(
        method: "POST",
        api: "/user/save_profile",
        data: payload,
        extraQuery: {"for": "employment"},
      );

      if (response != null &&
          response["status"] == 1 &&
          response["response"]?["data"] != null) {
        final experienceId = response["response"]["data"]["id"];

        final newExperience = Map<String, dynamic>.from(payload);
        newExperience["id"] = experienceId;

        widget.profileData["experience"] ??= [];

        final rawExperience = widget.profileData["experience"];

        if (rawExperience == null) {
          widget.profileData["experience"] = [];
        } else if (rawExperience is Map<String, dynamic>) {
          widget.profileData["experience"] = [rawExperience];
        } else if (rawExperience is List) {
          widget.profileData["experience"] = List<Map<String, dynamic>>.from(
            rawExperience,
          );
        }

        if (isEdit) {
          final index = widget.profileData["experience"].indexWhere(
            (e) => e["id"].toString() == exp?['id'].toString(),
          );

          if (index != -1) {
            final updated = Map<String, dynamic>.from(newExperience);
            updated["id"] = exp?['id'];
            widget.profileData["experience"][index] = updated;
          }
        } else {
          widget.profileData["experience"].add(newExperience);
        }

        Navigator.push(
          context,
          smoothRoute(Experience(profileData: widget.profileData)),
        );
      } else {
        throw Exception("API failed");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'failed_to_save_experience',
              fallback: "Failed to save experience",
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false; // 🔄 stop loading
        });
      }
    }
  }

  void _prefillExperience(Map<String, dynamic> exp) {
    jobtitleController.text = exp['title'] ?? '';
    companynameController.text = exp['company'] ?? '';
    locationController.text = exp['city'] ?? '';
    selectedCountryController.text = exp['country'] ?? '';
    selectedRole = exp['role'];
    descriptionController.text = exp['description'] ?? '';

    // ✅ FIXED MONTH/YEAR PREFILL
    startMonth = _monthNumberToName(exp['frommonth']) ?? "Month";
    startYear = exp['fromyear']?.toString() ?? "Year";

    currentlyWorking =
        exp['employment_is_working_on'] == 1 ||
        exp['employment_is_working_on'] == "1" ||
        exp['employment_is_working_on'] == true;

    if (!currentlyWorking) {
      endMonth = _monthNumberToName(exp['tomonth']) ?? "Month";
      endYear = exp['toyear']?.toString() ?? "Year";
    }
  }

  void _validateForm() {
    setState(() {
      jobTitleError = jobtitleController.text.trim().isEmpty ? "error" : null;
      companyError = companynameController.text.trim().isEmpty ? "error" : null;
      countryError = selectedCountryController.text.trim().isEmpty
          ? "error"
          : null;
      cityError = locationController.text.trim().isEmpty ? "error" : null;
      roleError = (selectedRole == null || selectedRole!.isEmpty)
          ? "error"
          : null;
      startDateError =
          (startMonth == null ||
              startMonth == "Month" ||
              startYear == null ||
              startYear == "Year")
          ? "error"
          : null;
      endDateError =
          (!currentlyWorking &&
              (endMonth == null ||
                  endMonth == "Month" ||
                  endYear == null ||
                  endYear == "Year"))
          ? "error"
          : null;
    });
  }

  bool get isFormValid =>
      jobTitleError == null &&
      companyError == null &&
      countryError == null &&
      cityError == null &&
      roleError == null &&
      startDateError == null &&
      endDateError == null;

  @override
  void initState() {
    super.initState();

    exp = widget.experienceData;
    isEdit = exp != null;

    startMonth = "Month";
    startYear = "Year";
    endMonth = "Month";
    endYear = "Year";

    if (isEdit) {
      _prefillExperience(exp!);
    }

    loadCountries();
  }

  @override
  void dispose() {
    jobtitleController.dispose();
    companynameController.dispose();
    locationController.dispose();
    selectedCountryController.dispose();
    descriptionController.dispose();
    countryFocusNode.dispose();
    _countryOverlayEntry?.remove();
    super.dispose();
  }

  Future<void> loadCountries() async {
    isCountryLoading = true;

    final rawList = await CountryService.fetchCountries();

    setState(() {
      countryList = rawList.map((item) {
        return {
          "name": item["country_name"], // ✅ UI expects this
          "code": item["country_code_short"], // ✅ IN (flag)
          "api_code": item["country_code"], // optional
        };
      }).toList();

      filteredCountries = List.from(countryList);
      isCountryLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4F1),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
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
                  Text(
                    isEdit
                        ? t('edit_experience', fallback: "Edit Experience")
                        : t('add_experience', fallback: "Add Experience"),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      OnboardingTextField(
                        controller: jobtitleController,
                        label: t('job_title', fallback: "Job title"),
                        isError: _hasSubmitted && jobTitleError != null,
                        errorText: null, // Removed error text
                        onChanged: (_) {
                          // Clear error when user types after submission attempt
                          if (_hasSubmitted && jobTitleError != null) {
                            setState(() {
                              jobTitleError = null;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      OnboardingTextField(
                        controller: companynameController,
                        label: t('company_name', fallback: "Company name"),
                        isError: _hasSubmitted && companyError != null,
                        errorText: null, // Removed error text
                        onChanged: (_) {
                          if (_hasSubmitted && companyError != null) {
                            setState(() {
                              companyError = null;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 12),
                      countryDropdown(),
                      const SizedBox(height: 12),

                      OnboardingTextField(
                        controller: locationController,
                        label: t('city', fallback: "City"),
                        isError: _hasSubmitted && cityError != null,
                        errorText: null, // Removed error text
                        onChanged: (_) {
                          if (_hasSubmitted && cityError != null) {
                            setState(() {
                              cityError = null;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      OnboardingDropdownField(
                        value: selectedRole,
                        hintText: t('role', fallback: "Role"),
                        items: role,
                        onChanged: (value) {
                          setState(() => selectedRole = value);
                          if (_hasSubmitted && roleError != null) {
                            setState(() {
                              roleError = null;
                            });
                          }
                        },
                        isError:
                            _hasSubmitted &&
                            roleError != null, // Added error border
                      ),
                      const SizedBox(height: 12),

                      Text(
                        t('start_datee', fallback: "Start Date"),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: OnboardingHalfDropdown(
                              value: startMonth,
                              hintText: t('month', fallback: "Month"),
                              items: months,
                              onChanged: (value) {
                                setState(() => startMonth = value);
                                if (_hasSubmitted && startDateError != null) {
                                  setState(() {
                                    startDateError = null;
                                  });
                                }
                              },
                              isError:
                                  _hasSubmitted &&
                                  startDateError != null, // Added error border
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OnboardingHalfDropdown(
                              value: startYear,
                              hintText: t('year', fallback: "Year"),
                              items: years,
                              onChanged: (value) {
                                setState(() => startYear = value);
                                if (_hasSubmitted && startDateError != null) {
                                  setState(() {
                                    startDateError = null;
                                  });
                                }
                              },
                              isError:
                                  _hasSubmitted &&
                                  startDateError != null, // Added error border
                            ),
                          ),
                        ],
                      ),

                      if (!currentlyWorking) ...[
                        const SizedBox(height: 12),

                        Text(
                          t('end_datee', fallback: "End Date"),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: OnboardingHalfDropdown(
                                value: endMonth,
                                hintText: t('month', fallback: "Month"),
                                items: months,
                                onChanged: (value) {
                                  setState(() => endMonth = value);
                                  if (_hasSubmitted && endDateError != null) {
                                    setState(() {
                                      endDateError = null;
                                    });
                                  }
                                },
                                isError:
                                    _hasSubmitted &&
                                    endDateError != null, // Added error border
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OnboardingHalfDropdown(
                                value: endYear,
                                hintText: t('year', fallback: "Year"),
                                items: years,
                                onChanged: (value) {
                                  setState(() => endYear = value);
                                  if (_hasSubmitted && endDateError != null) {
                                    setState(() {
                                      endDateError = null;
                                    });
                                  }
                                },
                                isError:
                                    _hasSubmitted &&
                                    endDateError != null, // Added error border
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 0),

                      Row(
                        children: [
                          Checkbox(
                            value: currentlyWorking,
                            activeColor: AppColors.primary,
                            onChanged: (value) {
                              setState(() {
                                currentlyWorking = value ?? false;

                                // Clear end date when checked
                                if (currentlyWorking) {
                                  endMonth = null;
                                  endYear = null;
                                }

                                // Clear end date error when toggling
                                if (_hasSubmitted && endDateError != null) {
                                  endDateError = null;
                                }
                              });
                            },
                          ),
                          Expanded(
                            child: Text(
                              t(
                                'currently_working_here',
                                fallback: "I am currently working here",
                              ),
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      PillDescriptionField(
                        controller: descriptionController,
                        hintText: t(
                          'write_description_here',
                          fallback: "Write description here...",
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              /// ➡ SAVE BUTTON (Pinned to bottom/keyboard)
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 0),
                child: FullWidthButton(
                  title: t('save', fallback: "Save"),
                  isLoading: isSaving,
                  onTap: isSaving ? null : _saveExperienceAndContinue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget countryDropdown() {
    if (isCountryLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return Builder(
      builder: (fieldContext) => CompositedTransformTarget(
        link: _layerLink,
        child: TextField(
          controller: selectedCountryController,
          focusNode: countryFocusNode,
          readOnly: false,
          cursorHeight: 18,
          cursorColor: Colors.grey,
          magnifierConfiguration: TextMagnifierConfiguration.disabled,
          decoration: InputDecoration(
            suffixIcon: const Icon(
              Icons.arrow_drop_down,
              color: Colors.grey,
              size: 24,
            ),
            hintText: t('select_country', fallback: "Select Country"),
            hintStyle: const TextStyle(
              color: Colors.black54,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            filled: true,
            fillColor: Colors.transparent,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(
                color: (_hasSubmitted && countryError != null)
                    ? Colors.red
                    : Colors.black12,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(
                color: (_hasSubmitted && countryError != null)
                    ? Colors.red
                    : Colors.black12,
                width: 1,
              ),
            ),
          ),
          onTap: () {
            _showCountryDropdown(fieldContext);
          },
          onChanged: (value) {
            _filterCountries(value);
            _showCountryDropdown(fieldContext);

            // Clear error when user types after submission attempt
            if (_hasSubmitted && countryError != null) {
              setState(() {
                countryError = null;
              });
            }
          },
        ),
      ),
    );
  }

  void _showCountryDropdown(BuildContext context) {
    if (_countryOverlayEntry != null) {
      _countryOverlayEntry?.remove();
      _countryOverlayEntry = null;
      countryFocusNode.unfocus();
      return;
    }

    final ScrollController scrollController = ScrollController();
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    if (filteredCountries.isEmpty) {
      filteredCountries = List.from(countryList);
    }

    _countryOverlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          /// BACKGROUND TAP DETECTOR (to close when tapping outside)
          GestureDetector(
            onTap: () {
              _countryOverlayEntry?.remove();
              _countryOverlayEntry = null;
              countryFocusNode.unfocus();
            },
            child: Container(
              color: Colors.transparent,
              width: double.infinity,
              height: double.infinity,
            ),
          ),

          Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 6),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Scrollbar(
                    controller: scrollController,
                    thumbVisibility: true,
                    child: ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.zero,
                      itemCount: filteredCountries.length,
                      itemBuilder: (context, index) {
                        final country = filteredCountries[index];

                        final name = country["name"]?.toString() ?? "";
                        final code = country["code"]?.toString() ?? "";

                        if (name.isEmpty) {
                          return const SizedBox.shrink(); // ⛔ skip invalid rows
                        }

                        return ListTile(
                          leading: code.length == 2
                              ? SizedBox(
                                  width: 28,
                                  height: 20,
                                  child: CountryFlag.fromCountryCode(
                                    code.toUpperCase(),
                                  ),
                                )
                              : const SizedBox(width: 28),
                          title: Text(name),
                          onTap: () {
                            selectedCountryController.text = name;
                            selectedCountry = country;

                            _countryOverlayEntry?.remove();
                            _countryOverlayEntry = null;
                            countryFocusNode.unfocus();

                            // Clear error when country is selected after submission attempt
                            if (_hasSubmitted && countryError != null) {
                              setState(() {
                                countryError = null;
                              });
                            }
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context, rootOverlay: true).insert(_countryOverlayEntry!);
  }

  void _filterCountries(String query) {
    setState(() {
      filteredCountries = countryList.where((c) {
        final name = c["name"];
        if (name == null) return false;
        return name.toString().toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }
}

String? _monthNumberToName(dynamic value) {
  if (value == null) return null;

  const months = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final int? index = int.tryParse(value.toString());
  if (index == null || index < 1 || index > 12) return null;

  return months[index];
}
