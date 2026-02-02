import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../Utils/auth_user.dart';
import '../../session/session.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_text_field.dart';

class EditBasicInfoSheet extends StatefulWidget {
  final String name;
  final String designation;
  final String countryCode;

  const EditBasicInfoSheet({
    Key? key,
    required this.name,
    required this.designation,
    required this.countryCode,
  }) : super(key: key);

  @override
  State<EditBasicInfoSheet> createState() => _EditBasicInfoSheetState();
}

class _EditBasicInfoSheetState extends State<EditBasicInfoSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _designationCtrl;
  late TextEditingController _searchCtrl;
  String? selectedCountryCode;
  String? selectedCountryName;
  List<Map<String, dynamic>> countries = [];
  List<Map<String, dynamic>> filteredCountries = [];
  bool isLoadingCountries = true;
  bool isDropdownOpen = false;

  final AuthUser _authUser = AuthUser();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.name);
    _designationCtrl = TextEditingController(text: widget.designation);
    _searchCtrl = TextEditingController();
    selectedCountryCode = widget.countryCode;
    _loadCountries();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCountries() async {
    try {
      final response = await _authUser.callApi(
        method: "GET",
        api: "/country",
        extraQuery: {
          "member_id": userSession.memberId,
          "originatesoft_lang": "en",
        },
      );

      if (response != null && response["status"] == 1) {
        final data = response["response"]?["data"];
        final list = data?["list"] as List?;

        if (list != null) {
          setState(() {
            countries = list.map<Map<String, dynamic>>((country) {
              return {
                "code": country["country_code_short"]?.toString().toLowerCase() ?? "",
                "name": country["country_name"]?.toString() ?? "",
                "fullCode": country["country_code"]?.toString() ?? "",
              };
            }).where((c) => c["code"] != null && c["code"].toString().length == 2).toList();

            countries.sort((a, b) => a["name"].compareTo(b["name"]));
            filteredCountries = List.from(countries);

            if (selectedCountryCode != null && selectedCountryCode!.isNotEmpty) {
              final currentCountry = countries.firstWhere(
                    (c) => c["code"].toLowerCase() == selectedCountryCode!.toLowerCase(),
                orElse: () => {"name": "", "code": "", "fullCode": ""},
              );
              selectedCountryName = currentCountry["name"];
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading countries: $e");
      setState(() {
        countries = [
          {"code": "us", "name": "United States", "fullCode": "USA"},
          {"code": "in", "name": "India", "fullCode": "IND"},
          {"code": "gb", "name": "United Kingdom", "fullCode": "GBR"},
          {"code": "ca", "name": "Canada", "fullCode": "CAN"},
          {"code": "au", "name": "Australia", "fullCode": "AUS"},
          {"code": "af", "name": "Afghanistan", "fullCode": "AFG"},
          {"code": "hk", "name": "Hong Kong", "fullCode": "HKG"},
        ];
        countries.sort((a, b) => a["name"].compareTo(b["name"]));
        filteredCountries = List.from(countries);

        if (selectedCountryCode != null && selectedCountryCode!.isNotEmpty) {
          final currentCountry = countries.firstWhere(
                (c) => c["code"].toLowerCase() == selectedCountryCode!.toLowerCase(),
            orElse: () => {"name": "", "code": "", "fullCode": ""},
          );
          selectedCountryName = currentCountry["name"];
        }
      });
    } finally {
      setState(() {
        isLoadingCountries = false;
      });
    }
  }

  void _filterCountries(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredCountries = List.from(countries);
      } else {
        filteredCountries = countries
            .where((country) =>
        country["name"].toLowerCase().contains(query.toLowerCase()) ||
            country["code"].toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _selectCountry(Map<String, dynamic> country) {
    setState(() {
      selectedCountryCode = country["code"];
      selectedCountryName = country["name"];
      isDropdownOpen = false;
      _searchCtrl.clear();
      _filterCountries("");
    });
  }

  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 2.0),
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

  Widget _buildCountryField() {
    return GestureDetector(
      onTap: () {
        if (!isLoadingCountries) {
          setState(() {
            isDropdownOpen = !isDropdownOpen;
            if (isDropdownOpen) {
              _searchCtrl.clear();
              _filterCountries("");
            }
          });
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isDropdownOpen ? AppColors.primary : Colors.black12,
            width: isDropdownOpen ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Selected country flag and name
            Expanded(
              child: selectedCountryCode != null && selectedCountryCode!.isNotEmpty
                  ? Row(
                children: [
                  if (selectedCountryCode!.length == 2)
                    SizedBox(
                      width: 24,
                      height: 16,
                      child: CountryFlag.fromCountryCode(
                        selectedCountryCode!.toUpperCase(),
                      ),
                    )
                  else
                    const SizedBox(width: 24, height: 16),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      selectedCountryName ?? "Select Country",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )
                  : const Text(
                "Select Country",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ),
            // Dropdown icon
            Icon(
              isDropdownOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down,
              size: 24,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountryDropdown() {
    if (!isDropdownOpen) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.4, // Max 40% of screen height
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black12),
              ),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _filterCountries,
                decoration: InputDecoration(
                  hintText: "Search country...",
                  hintStyle: const TextStyle(color: Colors.grey),
                  prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                    onPressed: () {
                      _searchCtrl.clear();
                      _filterCountries("");
                    },
                  )
                      : null,
                ),
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
          // Divider
          const Divider(height: 1, thickness: 1, color: Colors.black12),
          // Countries list
          Expanded(
            child: filteredCountries.isEmpty
                ? const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  "No countries found",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
                : Scrollbar(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: filteredCountries.length,
                separatorBuilder: (context, index) => const Divider(height: 1, color: Colors.black12),
                itemBuilder: (context, index) {
                  final country = filteredCountries[index];
                  final isSelected = country["code"] == selectedCountryCode;

                  return Material(
                    color: isSelected ? Colors.blue[50] : Colors.transparent,
                    child: InkWell(
                      onTap: () => _selectCountry(country),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            // Flag
                            if (country["code"] is String && (country["code"] as String).length == 2)
                              SizedBox(
                                width: 24,
                                height: 16,
                                child: CountryFlag.fromCountryCode(
                                  country["code"].toUpperCase(),
                                ),
                              )
                            else
                              const SizedBox(width: 24, height: 16),

                            const SizedBox(width: 12),

                            // Country name
                            Expanded(
                              child: Text(
                                country["name"] ?? "Unknown",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isSelected ? AppColors.primary : Colors.black87,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                            ),

                            // Check icon if selected
                            if (isSelected)
                              Icon(
                                Icons.check,
                                size: 20,
                                color: AppColors.primary,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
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
            });
          }
        },
        child: Container(
          height: 600,
          padding: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Header (fixed at top)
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
                  'Edit Basic Info',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),

              const SizedBox(height: 20),

              // Scrollable content area
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: [
                      _label('Name'),
                      const SizedBox(height: 8),
                      PillTextField(
                        controller: _nameCtrl,
                        hintText: "Enter your name",
                      ),
                      const SizedBox(height: 10),

                      _label('Designation'),
                      const SizedBox(height: 8),
                      PillTextField(
                        controller: _designationCtrl,
                        hintText: "Enter your designation",
                      ),
                      const SizedBox(height: 10),

                      _label('Country'),
                      const SizedBox(height: 8),

                      if (isLoadingCountries)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: const Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 10),
                              Text(
                                "Loading countries...",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCountryField(),
                            _buildCountryDropdown(),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              // Fixed button at the bottom
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: FullWidthButton(
                  title: "Save",
                  onTap: () {
                    if (selectedCountryCode == null || selectedCountryCode!.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please select a country"),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // Find the full 3-letter country code for backend
                    final selectedCountry = countries.firstWhere(
                          (c) => c["code"] == selectedCountryCode,
                      orElse: () => {"name": "", "code": "", "fullCode": ""},
                    );

                    Navigator.pop(context, {
                      "name": _nameCtrl.text.trim(),
                      "designation": _designationCtrl.text.trim(),
                      "countryCode": selectedCountryCode, // 2-letter code
                      "countryName": selectedCountryName ?? "",
                      "countryFullCode": selectedCountry["fullCode"], // 3-letter code for backend
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}