import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../Utils/auth_user.dart';
import '../../session/session.dart';
import '../buttons/full_width_button.dart';
import '../textfields/pill_description_field.dart';
import '../textfields/pill_text_field.dart';

class EditBasicInfoSheet extends StatefulWidget {
  final String name;
  final String designation;
  final String countryCode;
  final String description; // Add this

  const EditBasicInfoSheet({
    Key? key,
    required this.name,
    required this.designation,
    required this.countryCode,
    this.description = '', // Add with default empty string
  }) : super(key: key);

  @override
  State<EditBasicInfoSheet> createState() => _EditBasicInfoSheetState();
}

class _EditBasicInfoSheetState extends State<EditBasicInfoSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _designationCtrl;
  late TextEditingController _descriptionCtrl;
  late TextEditingController _searchCtrl;
  final FocusNode _searchFocusNode = FocusNode();
  String? selectedCountryCode;
  String? selectedCountryName;
  List<Map<String, dynamic>> countries = [];
  List<Map<String, dynamic>> filteredCountries = [];
  bool isLoadingCountries = true;
  bool isDropdownOpen = false;
  bool hasCountries = true;

  final AuthUser _authUser = AuthUser();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.name);
    _designationCtrl = TextEditingController(text: widget.designation);
    _descriptionCtrl = TextEditingController(text: widget.description); // Set initial description
    _searchCtrl = TextEditingController();
    selectedCountryCode = widget.countryCode;
    _loadCountries();
    _searchCtrl.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _filterCountries(_searchCtrl.text);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    _searchFocusNode.dispose();
    _descriptionCtrl.dispose();
    _nameCtrl.dispose();
    _designationCtrl.dispose();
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

        if (list != null && list.isNotEmpty) {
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
            hasCountries = countries.isNotEmpty;

            if (selectedCountryCode != null && selectedCountryCode!.isNotEmpty) {
              final currentCountry = countries.firstWhere(
                    (c) => c["code"].toLowerCase() == selectedCountryCode!.toLowerCase(),
                orElse: () => {"name": "", "code": "", "fullCode": ""},
              );
              selectedCountryName = currentCountry["name"];
            }
          });
        } else {
          // Empty list from backend
          setState(() {
            countries = [];
            filteredCountries = [];
            hasCountries = false;
          });
        }
      } else {
        // API returned error or empty
        setState(() {
          countries = [];
          filteredCountries = [];
          hasCountries = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading countries: $e");
      setState(() {
        countries = [];
        filteredCountries = [];
        hasCountries = false;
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
      _searchCtrl.clear();
      isDropdownOpen = false;
      _searchFocusNode.unfocus();
    });
  }

  void _toggleDropdown() {
    if (!hasCountries) return; // Don't open dropdown if no countries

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
      onTap: _toggleDropdown,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: Colors.black12,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Flag
            if (selectedCountryCode != null && selectedCountryCode!.isNotEmpty && selectedCountryCode!.length == 2)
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

            // Country name/text field
            Expanded(
              child: isDropdownOpen && hasCountries
                  ? TextField(
                controller: _searchCtrl,
                focusNode: _searchFocusNode,
                decoration: const InputDecoration(
                  hintText: "Search country...",
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              )
                  : Text(
                selectedCountryName ?? (hasCountries ? "Select Country" : "No country available"),
                style: TextStyle(
                  fontSize: 14,
                  color: selectedCountryName != null ? Colors.black87 : Colors.grey,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Dropdown icon - only show if countries exist
            if (hasCountries)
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
    if (!hasCountries) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 2),
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.35,
      ),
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
          separatorBuilder: (context, index) => const SizedBox(height: 2),
          itemBuilder: (context, index) {
            final country = filteredCountries[index];
            final isSelected = country["code"] == selectedCountryCode;

            return Material(
              color: Colors.transparent,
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
                            fontSize: 16,
                            color: Colors.black87,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
        height: MediaQuery.of(context).size.height * 0.73,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F4F1),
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const Text(
                'Edit Basic Info',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
                    const SizedBox(height: 15),

                    _label('Designation'),
                    const SizedBox(height: 8),
                    PillTextField(
                      controller: _designationCtrl,
                      hintText: "Enter your designation",
                    ),
                    const SizedBox(height: 15),

                    _label('Country'),
                    const SizedBox(height: 8),

                    if (isLoadingCountries)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(13),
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
                    else if (!hasCountries)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: const Text(
                          "No country is available",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCountryField(),
                          const SizedBox(height: 4),
                          _buildCountryDropdown(),
                        ],
                      ),

                    const SizedBox(height: 15),

                    _label('Description'),
                    const SizedBox(height: 8),
                    PillDescriptionField(
                      controller: _descriptionCtrl,
                      hintText: "Write about yourself...",
                    ),
                    Padding(
                      padding: const EdgeInsetsGeometry.fromSTEB(0, 30, 0, 20),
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
                            "description": _descriptionCtrl.text.trim(), // Added description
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

            // Fixed button at the bottom (outside scrollable area)

          ],
        ),
      ),
    );
  }
}