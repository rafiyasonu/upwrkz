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

class EditExperienceSheet extends StatefulWidget {
  final Map<String, dynamic> experienceData;

  const EditExperienceSheet({
    Key? key,
    required this.experienceData,
  }) : super(key: key);

  @override
  State<EditExperienceSheet> createState() => _EditExperienceSheetState();
}

class _EditExperienceSheetState extends State<EditExperienceSheet> {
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
  List<Map<String, dynamic>> countryList = [];
  List<Map<String, dynamic>> filteredCountries = [];

  final AuthUser authUser = AuthUser();

  late TextEditingController _searchCtrl;
  final FocusNode _searchFocusNode = FocusNode();

  String? selectedCountryCode;
  String? selectedCountryName;

  List<Map<String, dynamic>> countries = [];

  bool isLoadingCountries = true;
  bool isDropdownOpen = false;
  bool hasCountries = true;

  // Role mapping between numeric API values and display names
  // IMPORTANT: Include "0" as "Not Specified" or similar
  final Map<String, String> roleValueToName = {
    "0": "Not Specified",  // Add this for role value "0"
    "1": "Intern",
    "2": "Individual Contributor",
    "3": "Lead",
    "4": "Manager",
    "5": "Executive",
    "6": "Owner",
  };

  final Map<String, String> roleNameToValue = {
    "Not Specified": "0",  // Add this for the default option
    "Intern": "1",
    "Individual Contributor": "2",
    "Lead": "3",
    "Manager": "4",
    "Executive": "5",
    "Owner": "6",
  };

  final List<String> roleList = [
    "Not Specified",  // Add this as first option
    "Intern",
    "Individual Contributor",
    "Lead",
    "Manager",
    "Executive",
    "Owner",
  ];

  final List<String> months = [
    "Month","Jan","Feb","Mar","Apr","May","Jun",
    "Jul","Aug","Sep","Oct","Nov","Dec"
  ];

  final List<String> years = [
    "Year",
    ...List.generate(
      DateTime.now().year - 1970,
          (i) => (1970 + i).toString(),
    ).reversed
  ];

  @override
  void initState() {
    super.initState();

    _prefillData(widget.experienceData);

    _searchCtrl = TextEditingController();
    _searchCtrl.addListener(_onSearchChanged);

    _loadCountries();
  }

  void _prefillData(Map<String, dynamic> exp) {
    debugPrint('📝 Prefilling experience data: $exp');

    // Job Title
    jobTitleCtrl.text = exp["employment_title"]?.toString() ?? "";

    // Company
    companyCtrl.text = exp["employment_company"]?.toString() ?? "";

    // City - check both possible field names
    cityCtrl.text = exp["employment_city"]?.toString() ??
        exp["employment_location"]?.toString() ??
        "";

    // Country - Try multiple possible field names
    // The API returns country_name as null, so try to get from other sources
    String? countryValue = exp["country_name"]?.toString() ??
        exp["country"]?.toString() ??
        exp["employment_country"]?.toString() ??
        "";

    // If country is null/empty, try to get from memberInfo or default
    if (countryValue.isEmpty) {
      // You might want to set a default or leave empty
      countryValue = "";
    }

    countryCtrl.text = countryValue;

    // Store country name for pre-selection in dropdown
    if (countryValue.isNotEmpty) {
      selectedCountryName = countryValue;
      debugPrint('📝 Country prefilled: "$countryValue"');
    } else {
      debugPrint('📝 No country data available for this experience');
    }

    // Role - Map numeric values to display names
    String? rawRole = exp["employment_role"]?.toString() ??
        exp["role"]?.toString() ??
        "";

    debugPrint('📝 Raw role value from API: "$rawRole"');

    if (rawRole.isNotEmpty) {
      // Try to map numeric role to display name
      if (roleValueToName.containsKey(rawRole)) {
        selectedRole = roleValueToName[rawRole];
        debugPrint('✅ Mapped role value "$rawRole" to "${selectedRole}"');
      }
      // If it's already a display name, use it directly
      else if (roleList.contains(rawRole)) {
        selectedRole = rawRole;
        debugPrint('✅ Using direct role name "$selectedRole"');
      }
      // Try to parse as integer (1-6)
      else {
        final index = int.tryParse(rawRole);
        if (index != null && index >= 0 && index <= 6) {
          selectedRole = roleValueToName[rawRole] ?? roleList[0];
          debugPrint('✅ Converted numeric role "$rawRole" to "${selectedRole}"');
        } else {
          selectedRole = roleList[0]; // Default to "Not Specified"
          debugPrint('⚠️ Unknown role value: "$rawRole", defaulting to "${selectedRole}"');
        }
      }
    } else {
      selectedRole = roleList[0]; // Default to "Not Specified"
      debugPrint('⚠️ No role value found, defaulting to "${selectedRole}"');
    }

    // Description
    descriptionCtrl.text = exp["employment_description"]?.toString() ??
        exp["description"]?.toString() ??
        "";

    // Currently working - handle null case
    currentlyWorking = exp["employment_is_working_on"]?.toString() == "1";

    // Parse dates
    _parseDates(exp);

    debugPrint('✅ Prefilled - selectedRole: "$selectedRole"');
    debugPrint('✅ Prefilled - country: "$countryValue"');
    debugPrint('✅ Currently working: $currentlyWorking');
  }

  void _parseDates(Map<String, dynamic> exp) {
    // Try to parse from_date and to_date first (full dates from API)
    String? fromDate = exp["employment_from"]?.toString();
    String? toDate = exp["employment_to"]?.toString();

    if (fromDate != null && fromDate.isNotEmpty && fromDate != "0000-00-00") {
      try {
        DateTime date = DateTime.parse(fromDate);
        startMonth = _monthNumberToName(date.month.toString());
        startYear = date.year.toString();
        debugPrint('📅 Parsed from date: $startMonth $startYear');
      } catch (e) {
        debugPrint('❌ Error parsing from date: $e');
        _parseIndividualDates(exp);
      }
    } else {
      debugPrint('📅 No valid from date, checking individual fields');
      _parseIndividualDates(exp);
    }

    // Parse end date if not currently working
    if (!currentlyWorking) {
      if (toDate != null && toDate.isNotEmpty && toDate != "0000-00-00") {
        try {
          DateTime date = DateTime.parse(toDate);
          endMonth = _monthNumberToName(date.month.toString());
          endYear = date.year.toString();
          debugPrint('📅 Parsed to date: $endMonth $endYear');
        } catch (e) {
          debugPrint('❌ Error parsing to date: $e');
          endMonth = "Month";
          endYear = years.first;
        }
      } else {
        endMonth = "Month";
        endYear = years.first;
      }
    }
  }

  void _parseIndividualDates(Map<String, dynamic> exp) {
    // Start date from individual fields
    startMonth = exp["employment_from_month"]?.toString() ??
        exp["from_month"]?.toString() ??
        "Month";
    startYear = exp["employment_from_year"]?.toString() ??
        exp["from_year"]?.toString() ??
        years.first;

    // Ensure month is in correct format
    if (startMonth != "Month" && startMonth?.length == 2) {
      startMonth = _monthNumberToName(startMonth);
    }

    debugPrint('📅 Individual dates - start: $startMonth $startYear');
  }

  String? _monthNumberToName(String? monthNum) {
    if (monthNum == null) return "Month";

    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    // If it's already a month name, return it
    if (monthNames.contains(monthNum)) {
      return monthNum;
    }

    // Try to parse as number
    final int? index = int.tryParse(monthNum);
    if (index != null && index >= 1 && index <= 12) {
      return monthNames[index - 1];
    }

    return "Month";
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

          // Prefill selected country from experience data
          if (countryCtrl.text.isNotEmpty) {
            final found = countries.firstWhere(
                  (c) => c["name"].toLowerCase() == countryCtrl.text.toLowerCase(),
              orElse: () => {},
            );

            if (found.isNotEmpty) {
              setState(() {
                selectedCountryCode = found["code"];
                selectedCountryName = found["name"];
              });
              debugPrint('✅ Pre-selected country: ${found["name"]} (${found["code"]})');
            } else {
              debugPrint('⚠️ Could not find country match for: ${countryCtrl.text}');
              // Don't set selectedCountryName if not found in list
            }
          } else {
            debugPrint('📝 No country to pre-select');
          }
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

  @override
  void dispose() {
    jobTitleCtrl.dispose();
    companyCtrl.dispose();
    cityCtrl.dispose();
    countryCtrl.dispose();
    descriptionCtrl.dispose();

    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    _searchFocusNode.dispose();

    super.dispose();
  }

  Future<void> _saveExperience() async {
    // Validate required fields
    if (jobTitleCtrl.text.isEmpty || companyCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all required fields")),
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Get employment ID
      String employmentId = widget.experienceData["employment_id"]?.toString() ??
          widget.experienceData["id"]?.toString() ??
          "";

      // Prepare data for API
      Map<String, dynamic> formData = {
        "id": employmentId,
      };

      // Only send if NOT empty
      if (jobTitleCtrl.text.trim().isNotEmpty) {
        formData["title"] = jobTitleCtrl.text.trim();
      }

      if (companyCtrl.text.trim().isNotEmpty) {
        formData["company"] = companyCtrl.text.trim();
      }

      if (cityCtrl.text.trim().isNotEmpty) {
        formData["city"] = cityCtrl.text.trim();
      }

      // Send country name, not code
      if (countryCtrl.text.trim().isNotEmpty) {
        formData["country"] = countryCtrl.text.trim();
      }

      // Convert role display name to numeric value for API
      if (selectedRole != null && selectedRole!.isNotEmpty) {
        String roleValue = roleNameToValue[selectedRole] ?? "0";
        formData["role"] = roleValue;
        debugPrint('📤 Sending role: "$selectedRole" -> "$roleValue"');
      }

      // Month validation
      if (startMonth != null && startMonth != "Month") {
        formData["frommonth"] = startMonth!.toLowerCase();
      }

      if (startYear != null && startYear != "Year") {
        formData["fromyear"] = startYear;
      }

      if (!currentlyWorking) {
        if (endMonth != null && endMonth != "Month") {
          formData["tomonth"] = endMonth!.toLowerCase();
        }

        if (endYear != null && endYear != "Year") {
          formData["toyear"] = endYear;
        }
      }

      // Always send working status
      formData["employment_is_working_on"] = currentlyWorking ? "1" : "0";

      if (descriptionCtrl.text.trim().isNotEmpty) {
        formData["description"] = descriptionCtrl.text.trim();
      }

      debugPrint('📤 Sending experience data: $formData');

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

      Navigator.pop(context); // Remove loading dialog

      debugPrint('📥 Response: $response');

      if (response != null && response["status"] == 1) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Experience updated successfully"),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response?["message"] ?? "Failed to update experience"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error updating experience: $e");
      Navigator.pop(context); // Remove loading dialog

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
                child: const Text(
                  "Edit Experience",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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
                              value: startMonth,
                              items: months,
                              onChanged: (v) => setState(() => startMonth = v),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OnboardingHalfDropdown(
                              value: startYear,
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
                                value: endMonth,
                                items: months,
                                onChanged: (v) => setState(() => endMonth = v),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OnboardingHalfDropdown(
                                value: endYear,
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
                  title: "Save Changes",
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
                  // Prefix Icon (Flag or Default Icon)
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
                      style: TextStyle(
                          color: selectedCountryName != null
                              ? Colors.black87
                              : Colors.black87,
                          fontSize: 14
                      ),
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

  void _filterCountries(String query) {
    filteredCountries = countries.where((c) {
      final name = c["name"]?.toString().toLowerCase() ?? "";
      return name.contains(query.toLowerCase());
    }).toList();

    setState(() {});
  }

  void _onSearchChanged() {
    _filterCountries(_searchCtrl.text);
  }

  void _selectCountry(Map<String, dynamic> country) {
    setState(() {
      selectedCountryCode = country["code"];
      selectedCountryName = country["name"];
      countryCtrl.text = country["name"];

      _searchCtrl.clear();
      isDropdownOpen = false;
      _searchFocusNode.unfocus();
    });
  }

  void _toggleDropdown() {
    if (!hasCountries) return;

    setState(() {
      isDropdownOpen = !isDropdownOpen;

      if (isDropdownOpen) {
        _searchCtrl.clear();
        _filterCountries("");
        Future.delayed(const Duration(milliseconds: 100), () {
          _searchFocusNode.requestFocus();
        });
      } else {
        _searchFocusNode.unfocus();
      }
    });
  }
}