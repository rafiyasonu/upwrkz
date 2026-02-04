import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/add_education.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/experience.dart';

import '../../../../Utils/auth_user.dart';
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

class _AddExperienceState extends State<AddExperience>{
  final TextEditingController jobtitleController = TextEditingController();
  final TextEditingController companynameController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController selectedCountryController = TextEditingController();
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

  String? jobTitleError;
  String? companyError;
  String? countryError;
  String? cityError;
  String? roleError;
  String? startDateError;
  String? endDateError;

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
    "Intern",
    "Individual Contributor",
    "Lead",
    "Manager",
    "Executive",
    "Owner",
  ];

  String? startMonth;
  String? startYear;
  String? endMonth;
  String? endYear;

  final List<String> months = [
    "Month", "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
  ];

  final List<String> years = [
    "Year", "2018", "2019", "2020", "2021", "2022", "2023", "2024"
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
      if (!currentlyWorking)
        "toyear": endYear != "Year" ? endYear : null,
      "description": descriptionController.text.trim(),
    }..removeWhere((key, value) => value == null || value == "");
  }

  Future<void> _saveExperienceAndContinue() async {
    final authUser = AuthUser();

    final payload = _buildExperiencePayload();

    print("📦 EXPERIENCE PAYLOAD = $payload");

    final response = await authUser.callApi(
      method: "POST",
      api: "/user/save_profile",
      data: payload,
      extraQuery: {
        "for": "employment",
      },
    );

    print("📥 EXPERIENCE RESPONSE = $response");

    if (response != null &&
        response["status"] == 1 &&
        response["response"]?["data"] != null) {

      final experienceId = response["response"]["data"]["id"];

      // build experience map safely
      final newExperience = Map<String, dynamic>.from(payload);
      newExperience["id"] = experienceId;

      // ensure list exists
      widget.profileData["experience"] ??= [];

      // 🔥 NORMALIZE EXPERIENCE TO LIST
      final rawExperience = widget.profileData["experience"];

      if (rawExperience == null) {
        widget.profileData["experience"] = [];
      } else if (rawExperience is Map<String, dynamic>) {
        widget.profileData["experience"] = [rawExperience];
      } else if (rawExperience is List) {
        widget.profileData["experience"] = List<Map<String, dynamic>>.from(rawExperience);
      }


      if (isEdit) {
        final index = widget.profileData["experience"].indexWhere(
              (e) => e["id"].toString() == exp?['id'].toString(),
        );

        if (index != -1) {
          final updated = Map<String, dynamic>.from(newExperience);
          updated["id"] = exp?['id']; // keep same id
          widget.profileData["experience"][index] = updated;
        }
      } else {
        widget.profileData["experience"].add(newExperience);
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Experience(profileData: widget.profileData),
        ),
      );
    }
 else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to save experience")),
      );
    }
  }
  bool _isFormValid() {
    if (jobtitleController.text.trim().isEmpty) return false;
    if (companynameController.text.trim().isEmpty) return false;
    if (selectedCountryController.text.trim().isEmpty) return false;
    if (locationController.text.trim().isEmpty) return false;

    // Role required
    if (selectedRole == null || selectedRole!.isEmpty) return false;

    // Start date required
    if (startMonth == null || startMonth == "Month") return false;
    if (startYear == null || startYear == "Year") return false;

    // End date required only if NOT currently working
    if (!currentlyWorking) {
      if (endMonth == null || endMonth == "Month") return false;
      if (endYear == null || endYear == "Year") return false;
    }

    return true;
  }

  void _prefillExperience(Map<String, dynamic> exp) {
    jobtitleController.text = exp['title'] ?? '';
    companynameController.text = exp['company'] ?? '';
    locationController.text = exp['city'] ?? '';
    selectedCountryController.text = exp['country'] ?? '';
    selectedRole = exp['role'];
    descriptionController.text = exp['description'] ?? '';

    // ✅ FIXED MONTH/YEAR PREFILL
    startMonth = _monthNumberToName(exp['frommonth']);
    startYear = exp['fromyear']?.toString();

    currentlyWorking =
        exp['employment_is_working_on'] == 1 ||
            exp['employment_is_working_on'] == "1" ||
            exp['employment_is_working_on'] == true;

    if (!currentlyWorking) {
      endMonth = _monthNumberToName(exp['tomonth']);
      endYear = exp['toyear']?.toString();
    }
  }

  void _validateForm() {
    setState(() {
      jobTitleError =
      jobtitleController.text.trim().isEmpty ? "Job title is required" : null;

      companyError =
      companynameController.text.trim().isEmpty ? "Company name is required" : null;

      countryError =
      selectedCountryController.text.trim().isEmpty ? "Country is required" : null;

      cityError =
      locationController.text.trim().isEmpty ? "City is required" : null;

      roleError =
      (selectedRole == null || selectedRole!.isEmpty) ? "Role is required" : null;

      startDateError =
      (startMonth == null || startMonth == "Month" || startYear == null || startYear == "Year")
          ? "Start date is required"
          : null;

      endDateError = (!currentlyWorking &&
          (endMonth == null ||
              endMonth == "Month" ||
              endYear == null ||
              endYear == "Year"))
          ? "End date is required"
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

    // 🔥 LISTENERS FOR LIVE VALIDATION
    jobtitleController.addListener(_validateForm);
    companynameController.addListener(_validateForm);
    locationController.addListener(_validateForm);
    selectedCountryController.addListener(_validateForm);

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
          "name": item["country_name"],                 // ✅ UI expects this
          "code": item["country_code_short"],           // ✅ IN (flag)
          "api_code": item["country_code"],             // optional
        };
      }).toList();

      filteredCountries = List.from(countryList);
      isCountryLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
return Scaffold(
  backgroundColor: AppColors.backgroundColor,
  body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(0, 0, 0, 10),
                child: Row(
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
                            builder: (_) => AddEducation(profileData: widget.profileData),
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
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                              "4",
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
                                color: Colors.blueGrey,
                                shape: BoxShape.circle,
                              ),
                              child: const Text(
                                "4",
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Section Title
                      Center(
                        child: const Text(
                          "Add your experience",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      OnboardingTextField(
                        controller: jobtitleController,
                        label: "Job title",
                        isError: jobTitleError != null,
                        errorText: jobTitleError,
                      ),
                      const SizedBox(height: 15),

                      OnboardingTextField(
                        controller: companynameController,
                        label: "Company name",
                        isError: companyError != null,
                        errorText: companyError,
                      ),

                      const SizedBox(height: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          countryDropdown(),
                          if (countryError != null) ...[
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Text(
                                countryError!,
                                style: const TextStyle(color: Colors.red, fontSize: 12),
                              ),
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 15),
                      OnboardingTextField(
                        controller: locationController,
                        label: "City",
                        isError: cityError != null,
                        errorText: cityError,
                      ),
                      const SizedBox(height: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OnboardingDropdownField(
                            value: selectedRole,
                            hintText: "Role",
                            items: role,
                            onChanged: (value) {
                              setState(() => selectedRole = value);
                              _validateForm();
                            },
                          ),
                          if (roleError != null) ...[
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Text(
                                roleError!,
                                style: const TextStyle(color: Colors.red, fontSize: 12),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 15),


                      const Text("Start Date",
                          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 13)),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: OnboardingHalfDropdown(
                              value: startMonth,
                              items: months,
                              onChanged: (value) {
                                setState(() => startMonth = value);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OnboardingHalfDropdown(
                              value: startYear,
                              items: years,
                              onChanged: (value) {
                                setState(() => startYear = value);
                              },
                            ),
                          ),
                        ],
                      ),
                      if (startDateError != null) ...[
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            startDateError!,
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      ],

                      if (!currentlyWorking) ...[
                        const SizedBox(height: 15),

                        const Text(
                          "End Date",
                          style: TextStyle(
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
                                items: months,
                                onChanged: (value) {
                                  setState(() => endMonth = value);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OnboardingHalfDropdown(
                                value: endYear,
                                items: years,
                                onChanged: (value) {
                                  setState(() => endYear = value);
                                },
                              ),
                            ),
                          ],
                        ),
                        if (!currentlyWorking && endDateError != null) ...[
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Text(
                              endDateError!,
                              style: const TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                        ],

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
                      const SizedBox(height: 5),
                      PillDescriptionField(
                        controller: descriptionController,
                        hintText: "Write description here...",
                      ),
                      const SizedBox(height: 10),

                      const SizedBox(height: 20),

                      FullWidthButton(
                        title: "Next",
                        onTap: () {
                          _validateForm();
                          if (!isFormValid) return;

                          _saveExperienceAndContinue();
                        },

                      ),
                    ],
                  ),

                ),
              ),

            ],
          ),
      )
  ),
);
  }

  // Widget jobtypeField() {
  //   return InputDecorator(
  //     decoration: InputDecoration(
  //       filled: true,
  //       fillColor: Colors.white,
  //       labelText: "Select category",
  //       floatingLabelBehavior: FloatingLabelBehavior.never,
  //       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  //       enabledBorder: OutlineInputBorder(
  //         borderSide: const BorderSide(color: Colors.grey, width: 1.5),
  //         borderRadius: BorderRadius.circular(30),
  //       ),
  //       focusedBorder: OutlineInputBorder(
  //         borderSide: const BorderSide(color: Colors.grey, width: 1.5),
  //         borderRadius: BorderRadius.circular(30),
  //       ),
  //     ),
  //     child: DropdownButtonHideUnderline(
  //       child: DropdownButton<String>(
  //         value: selectedRole,
  //         isExpanded: true,
  //         hint: const Text("Select job type", style: TextStyle(color: Colors.black54)),
  //         items: role.map((cat) {
  //           return DropdownMenuItem(
  //             value: cat,
  //             child: Text(cat, style: const TextStyle(color: Colors.black87)),
  //           );
  //         }).toList(),
  //         onChanged: (value) {
  //           if (value == null) return;
  //           setState(() => selectedRole = value);
  //         },
  //         icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
  //       ),
  //     ),
  //   );
  // }

  // Widget _dropdown(String? value, List<String> items, Function(String?) onChange) {
  //   return DropdownButtonHideUnderline(
  //     child: DropdownButton2<String>(
  //       isExpanded: true,
  //       value: value,
  //
  //       hint: Text(
  //         items.first,
  //         style: const TextStyle(color: Colors.grey, fontSize: 14),
  //       ),
  //
  //       items: items
  //           .map((e) => DropdownMenuItem<String>(
  //         value: e,
  //         child: Text(
  //           e,
  //           style: const TextStyle(color: Colors.black),
  //         ),
  //       ))
  //           .toList(),
  //
  //       onChanged: onChange,
  //
  //       // 🔽 CHANGE DROPDOWN ARROW COLOR HERE
  //       iconStyleData: IconStyleData(
  //         icon: const Icon(
  //           Icons.arrow_drop_down,
  //           color: Colors.grey,   // <-- your color here
  //           size: 22,
  //         ),
  //       ),
  //
  //       // BUTTON STYLE
  //       buttonStyleData: ButtonStyleData(
  //         height: 48,
  //         padding: const EdgeInsets.symmetric(horizontal: 16),
  //         decoration: BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.circular(30),
  //           border: Border.all(color: Colors.black12),
  //         ),
  //       ),
  //
  //       // DROPDOWN STYLE
  //       dropdownStyleData: DropdownStyleData(
  //         maxHeight: 200,
  //         decoration: BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.circular(12),
  //         ),
  //
  //         scrollbarTheme: ScrollbarThemeData(
  //           radius: const Radius.circular(8),
  //           thickness: MaterialStateProperty.all(4),
  //           thumbColor: MaterialStateProperty.all(Colors.grey.shade400),
  //         ),
  //       ),
  //
  //       menuItemStyleData: const MenuItemStyleData(
  //         height: 42,
  //       ),
  //     ),
  //   );
  // }

  Widget countryDropdown() {
    if (isCountryLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Builder(
      builder: (fieldContext) => CompositedTransformTarget(
        link: _layerLink,
        child: TextField(
          controller: selectedCountryController,
          focusNode: countryFocusNode,
          readOnly: false,
          decoration: InputDecoration(
            // prefixIcon: const Icon(Icons.public, color: Colors.grey, size: 18),
            suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 24),
            hintText: "Select Country",
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Colors.black12, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Colors.black12, width: 1),
            ),
          ),

          onTap: () {
            _showCountryDropdown(fieldContext);   // ← use field context
          },

          onChanged: (value) {
            _filterCountries(value);
            _showCountryDropdown(fieldContext);   // ← use field context
          },
        ),
      ),
    );
  }
  void _showCountryDropdown(BuildContext context) {
    if (_countryOverlayEntry != null) {
      _countryOverlayEntry!.remove();
      _countryOverlayEntry = null;
    }
    final ScrollController _scrollController = ScrollController();

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    if (filteredCountries.isEmpty) {
      filteredCountries = List.from(countryList);
    }

    _countryOverlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 6),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            child: Container(
                height: 270,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  child: ListView.builder(
                    controller: _scrollController,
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
                          child: CountryFlag.fromCountryCode(code.toUpperCase()),
                        )
                            : const SizedBox(width: 28),

                        title: Text(name),

                        onTap: () {
                          selectedCountryController.text = name;
                          selectedCountry = country;

                          _countryOverlayEntry?.remove();
                          _countryOverlayEntry = null;
                        },
                      );
                    },
                  ),
                )
            ),
          ),
        ),
      ),
    );

    Overlay.of(context, rootOverlay: true).insert(_countryOverlayEntry!);

  }
  void _filterCountries(String query) {
    setState(() {
      filteredCountries = countryList
          .where((c) {
        final name = c["name"];
        if (name == null) return false;
        return name
            .toString()
            .toLowerCase()
            .contains(query.toLowerCase());
      })
          .toList();
    });
  }

}

String? _monthNumberToName(dynamic value) {
  if (value == null) return null;

  const months = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  final int? index = int.tryParse(value.toString());
  if (index == null || index < 1 || index > 12) return null;

  return months[index];
}
