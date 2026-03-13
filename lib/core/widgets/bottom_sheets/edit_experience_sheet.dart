import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import '../../../features/authentication/services/country_service.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/onboarding_textfield.dart';
import '../textfields/onboarding_dropdown_field.dart';
import '../textfields/onboarding_half_dropdown.dart';
import '../textfields/pill_description_field.dart';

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

  final FocusNode countryFocusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _countryOverlayEntry;

  final List<String> roleList = [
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

  final List<String> years =
  List.generate(30, (i) => "${2025 - i}");

  @override
  void initState() {
    super.initState();
    _prefillData(widget.experienceData);
    _loadCountries();

    countryFocusNode.addListener(() {
      if (!countryFocusNode.hasFocus) {
        _countryOverlayEntry?.remove();
        _countryOverlayEntry = null;
      }
    });
  }

  void _prefillData(Map<String, dynamic> exp) {
    jobTitleCtrl.text = exp["employment_title"] ?? "";
    companyCtrl.text = exp["employment_company"] ?? "";
    cityCtrl.text = exp["employment_location"] ?? "";
    countryCtrl.text = exp["country"] ?? "";
    selectedRole = exp["role"];
    descriptionCtrl.text = exp["description"] ?? "";

    startMonth = exp["from_month"] ?? "Month";
    startYear = exp["from_year"] ?? years.first;

    currentlyWorking = exp["employment_is_working_on"].toString() == "1";

    if (!currentlyWorking) {
      endMonth = exp["to_month"] ?? "Month";
      endYear = exp["to_year"] ?? years.first;
    }
  }

  Future<void> _loadCountries() async {
    countryList = await CountryService.fetchCountries();
    setState(() => isCountryLoading = false);
  }

  @override
  void dispose() {
    jobTitleCtrl.dispose();
    companyCtrl.dispose();
    cityCtrl.dispose();
    countryCtrl.dispose();
    descriptionCtrl.dispose();
    countryFocusNode.dispose();
    _countryOverlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 700,
        padding: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Color(0xFFF6F4F1),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  child: Column(
                    children: [
                      OnboardingTextField(
                        controller: jobTitleCtrl,
                        label: "Job title",
                      ),
                      const SizedBox(height: 15),

                      OnboardingTextField(
                        controller: companyCtrl,
                        label: "Company name",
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
                        hintText: "Role",
                        items: roleList,
                        onChanged: (v) => setState(() => selectedRole = v),
                      ),
                      const SizedBox(height: 15),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Start Date",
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
                            "End Date",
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

                      PillDescriptionField(
                        controller: descriptionCtrl,
                        hintText: "Write description here...",
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            FullWidthButton(
              title: "Save",
              onTap: () {
                Navigator.pop(context, {
                  "id": widget.experienceData["id"],
                  "title": jobTitleCtrl.text.trim(),
                  "company": companyCtrl.text.trim(),
                  "country": countryCtrl.text.trim(),
                  "city": cityCtrl.text.trim(),
                  "role": selectedRole,
                  "fromMonth": startMonth,
                  "fromYear": startYear,
                  "toMonth": currentlyWorking ? null : endMonth,
                  "toYear": currentlyWorking ? null : endYear,
                  "currentlyWorking": currentlyWorking,
                  "description": descriptionCtrl.text.trim(),
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _countryDropdown() {
    if (isCountryLoading) {
      return const CircularProgressIndicator();
    }

    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: countryCtrl,
        focusNode: countryFocusNode,
        decoration: InputDecoration(
          hintText: "Select Country",
          hintStyle: TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 22),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(
              color: Colors.black12,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(
              color: Colors.black12,
              width: 1,
            ),
          ),
        ),
        onTap: () => _showCountryOverlay(),
        onChanged: _filterCountries,
      ),
    );
  }

  void _showCountryOverlay() {
    _countryOverlayEntry?.remove();
    filteredCountries =
    filteredCountries.isEmpty ? countryList : filteredCountries;

    _countryOverlayEntry = OverlayEntry(
      builder: (_) => Positioned(
        width: MediaQuery.of(context).size.width - 36,
        child: CompositedTransformFollower(
          link: _layerLink,
          offset: const Offset(0, 56),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: filteredCountries.length,
              itemBuilder: (_, i) {
                final c = filteredCountries[i];
                return ListTile(
                  leading: CountryFlag.fromCountryCode(c["code"]),
                  title: Text(c["name"]),
                  onTap: () {
                    countryCtrl.text = c["name"];
                    _countryOverlayEntry?.remove();
                  },
                );
              },
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_countryOverlayEntry!);
  }

  void _filterCountries(String query) {
    filteredCountries = countryList
        .where((c) =>
        c["name"].toLowerCase().contains(query.toLowerCase()))
        .toList();
    _showCountryOverlay();
  }
}
