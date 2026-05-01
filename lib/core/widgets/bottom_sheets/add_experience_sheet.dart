import 'dart:convert';
import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import '../../../features/authentication/services/country_service.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/onboarding_textfield.dart';
import '../textfields/onboarding_dropdown_field.dart';
import '../textfields/onboarding_half_dropdown.dart';
import '../textfields/pill_description_field.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/session/session.dart';
import '../../localization/t.dart';

class AddExperienceSheet extends StatefulWidget {
  const AddExperienceSheet({Key? key}) : super(key: key);

  @override
  State<AddExperienceSheet> createState() => _AddExperienceSheetState();
}

class _AddExperienceSheetState extends State<AddExperienceSheet> {
  final TextEditingController jobTitleCtrl = TextEditingController();
  final TextEditingController companyCtrl = TextEditingController();
  final TextEditingController cityCtrl = TextEditingController();
  final TextEditingController countryCtrl = TextEditingController();
  final TextEditingController descriptionCtrl = TextEditingController();

  bool currentlyWorking = false;
  String? selectedRole;

  String? startMonth;
  String? startYear;
  String? endMonth;
  String? endYear;

  bool isCountryLoading = true;
  List<Map<String, dynamic>> countries = [];
  List<Map<String, dynamic>> filteredCountries = [];
  bool isLoadingCountries = true;
  bool isDropdownOpen = false;
  bool hasCountries = true;
  String? selectedCountryCode;
  String? selectedCountryName;

  late TextEditingController _searchCtrl;
  final FocusNode _searchFocusNode = FocusNode();

  final AuthUser authUser = AuthUser();

  // Role mapping between numeric API values and display names
  final Map<String, String> roleNameToValue = {
    "Not Specified": "0",
    "Intern": "1",
    "Individual Contributor": "2",
    "Lead": "3",
    "Manager": "4",
    "Executive": "5",
    "Owner": "6",
  };

  final List<String> roleList = [
    "Not Specified",
    "Intern",
    "Individual Contributor",
    "Lead",
    "Manager",
    "Executive",
    "Owner",
  ];

  final List<String> months = [
    "Month", "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];

  final List<String> years = [
    "Year",
    ...List.generate(2026 - 1980 + 1,
            (index) => (2026 - index).toString()),
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
    _searchCtrl.addListener(_onSearchChanged);
    _loadCountries();
    selectedRole = roleList[0]; // Default to Not Specified
  }

  Future<void> _loadCountries() async {
    try {
      final response = await authUser.callApi(
        method: "GET",
        api: "/country",
        extraQuery: {
          "member_id": userSession.memberId,
          "originatesoft_lang": "en",
        },
      );

      if (response != null && response["status"] == 1) {
        final list = response["response"]?["data"]?["list"] as List?;

        if (list != null && list.isNotEmpty) {
          countries = list.map<Map<String, dynamic>>((country) {
            return {
              "code": country["country_code_short"]?.toString().toLowerCase() ?? "",
              "name": country["country_name"]?.toString() ?? "",
            };
          }).where((c) => c["code"].length == 2).toList();

          countries.sort((a, b) => a["name"].compareTo(b["name"]));
          filteredCountries = List.from(countries);
          hasCountries = countries.isNotEmpty;
        } else {
          hasCountries = false;
        }
      } else {
        hasCountries = false;
      }
    } catch (e) {
      debugPrint("Error loading countries: $e");
      hasCountries = false;
    } finally {
      setState(() => isLoadingCountries = false);
    }
  }

  void _onSearchChanged() {
    _filterCountries(_searchCtrl.text);
  }

  void _filterCountries(String query) {
    setState(() {
      filteredCountries = countries.where((c) {
        final name = c["name"]?.toString().toLowerCase() ?? "";
        return name.contains(query.toLowerCase());
      }).toList();
    });
  }

  void _toggleDropdown() {
    setState(() {
      isDropdownOpen = !isDropdownOpen;
      if (isDropdownOpen) {
        _searchFocusNode.requestFocus();
      } else {
        _searchCtrl.clear();
        _filterCountries("");
      }
    });
  }

  void _selectCountry(Map<String, dynamic> country) {
    setState(() {
      selectedCountryCode = country["code"];
      selectedCountryName = country["name"];
      countryCtrl.text = country["name"];
      isDropdownOpen = false;
      _searchCtrl.clear();
      _filterCountries("");
    });
    _searchFocusNode.unfocus();
  }

  Future<void> _saveExperience() async {
    if (jobTitleCtrl.text.isEmpty || companyCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all required fields")),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      Map<String, dynamic> formData = {
        "title": jobTitleCtrl.text.trim(),
        "company": companyCtrl.text.trim(),
      };

      if (cityCtrl.text.trim().isNotEmpty) {
        formData["city"] = cityCtrl.text.trim();
      }

      // Send country code (2-letter, e.g. "IN")
      if (selectedCountryCode != null && selectedCountryCode!.isNotEmpty) {
        formData["country"] = selectedCountryCode!.toUpperCase();
      } else if (countryCtrl.text.trim().isNotEmpty) {
        formData["country"] = countryCtrl.text.trim();
      }

      if (selectedRole != null && selectedRole != "Not Specified") {
        formData["role"] = roleNameToValue[selectedRole] ?? "0";
      }

      // Dates - send numeric months (e.g., 3 for March)
      if (startMonth != null && startMonth != "Month") {
        int monthIdx = months.indexOf(startMonth!);
        if (monthIdx > 0) {
          formData["frommonth"] = monthIdx.toString();
        }
      }

      if (startYear != null && startYear != "Year") {
        formData["fromyear"] = startYear;
      }

      if (!currentlyWorking) {
        if (endMonth != null && endMonth != "Month") {
          int monthIdx = months.indexOf(endMonth!);
          if (monthIdx > 0) {
            formData["tomonth"] = monthIdx.toString();
          }
        }
        if (endYear != null && endYear != "Year") {
          formData["toyear"] = endYear;
        }
      }

      formData["employment_is_working_on"] = currentlyWorking ? "1" : "0";

      if (descriptionCtrl.text.trim().isNotEmpty) {
        formData["description"] = descriptionCtrl.text.trim();
      }


      final response = await authUser.callApi(
        method: "POST",
        api: "/user/save_profile",
        extraQuery: {
          "for": "employment",
          "originatesoft_lang": "en",
          "member_id": userSession.memberId,
        },
        data: formData,
      );

      Navigator.pop(context);

      if (response != null && response["status"] == 1) {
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
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response?["message"] ?? "Failed to add experience"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      Navigator.pop(context);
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
    jobTitleCtrl.dispose();
    companyCtrl.dispose();
    cityCtrl.dispose();
    countryCtrl.dispose();
    descriptionCtrl.dispose();
    _searchCtrl.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GestureDetector(
        onTap: () {
          if (isDropdownOpen) {
            setState(() {
              isDropdownOpen = false;
              _searchCtrl.clear();
              _filterCountries("");
              _searchFocusNode.unfocus();
            });
          }
        },
        child: Container(
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: BoxDecoration(
            color: Color(0xFFF6F4F1),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Text(
                  t('add_experience', fallback: "Add Experience"),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),

              const SizedBox(height: 20),

              // Form Fields
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: [
                      OnboardingTextField(
                        controller: jobTitleCtrl,
                        label: "Job title *",
                      ),
                      const SizedBox(height: 15),

                      OnboardingTextField(
                        controller: companyCtrl,
                        label: "Company name *",
                      ),
                      const SizedBox(height: 15),

                      _countryDropdown(),
                      const SizedBox(height: 15),

                      OnboardingTextField(
                        controller: cityCtrl,
                        label: "City",
                      ),
                      const SizedBox(height: 15),

                      OnboardingDropdownField(
                        value: selectedRole,
                        hintText: "Select Role",
                        items: roleList,
                        onChanged: (v) => setState(() => selectedRole = v),
                      ),
                      const SizedBox(height: 15),

                      // Start Date
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Start Date *",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OnboardingHalfDropdown(
                              value: startMonth ?? "Month",
                              items: months,
                              onChanged: (v) => setState(() => startMonth = v),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OnboardingHalfDropdown(
                              value: startYear ?? "Year",
                              items: years,
                              onChanged: (v) => setState(() => startYear = v),
                            ),
                          ),
                        ],
                      ),

                      if (!currentlyWorking) ...[
                        const SizedBox(height: 15),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "End Date *",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OnboardingHalfDropdown(
                                value: endMonth ?? "Month",
                                items: months,
                                onChanged: (v) => setState(() => endMonth = v),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OnboardingHalfDropdown(
                                value: endYear ?? "Year",
                                items: years,
                                onChanged: (v) => setState(() => endYear = v),
                              ),
                            ),
                          ],
                        ),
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
                            child: Text("I am currently working here"),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      // Description
                      PillDescriptionField(
                        controller: descriptionCtrl,
                        hintText: "Write description here...",
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),

              // Save Button
              Padding(
                padding: const EdgeInsets.all(18),
                child: FullWidthButton(
                  title: "Add Experience",
                  onTap: _saveExperience,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countryDropdown() {
    if (isLoadingCountries) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!hasCountries) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black12),
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Text("No country available"),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _toggleDropdown,
          child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    alignment: Alignment.center,
                    child: selectedCountryCode != null
                        ? SizedBox(
                      height: 16,
                      width: 24,
                      child: CountryFlag.fromCountryCode(
                        selectedCountryCode!.toUpperCase(),
                      ),
                    )
                        : const Icon(Icons.public, size: 20, color: Colors.black45),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: isDropdownOpen
                        ? TextField(
                      controller: _searchCtrl,
                      focusNode: _searchFocusNode,
                      decoration: const InputDecoration(
                        hintText: "Search country...",
                        hintStyle: TextStyle(color: Colors.black87, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    )
                        : Text(
                      selectedCountryName ?? "Select Country",
                      style: const TextStyle(color: Colors.black87, fontSize: 14),
                    ),
                  ),
                  Icon(
                    isDropdownOpen
                        ? Icons.arrow_drop_up
                        : Icons.arrow_drop_down,
                  ),
                ],
              )
          ),
        ),

        if (isDropdownOpen)
          Container(
            margin: const EdgeInsets.only(top: 4),
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: filteredCountries.isEmpty
                ? const Center(child: Text("No countries found"))
                : ListView.builder(
              itemCount: filteredCountries.length,
              itemBuilder: (_, i) {
                final c = filteredCountries[i];
                return ListTile(
                  leading: SizedBox(
                    width: 24,
                    height: 16,
                    child: CountryFlag.fromCountryCode(
                      c["code"].toUpperCase(),
                    ),
                  ),
                  title: Text(c["name"]),
                  onTap: () => _selectCountry(c),
                );
              },
            ),
          ),
      ],
    );
  }
}
