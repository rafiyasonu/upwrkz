import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../features/freelancer_list/data/models/freelancer_filter_model.dart';
import '../../../features/freelancer_list/services/freelancer_filter_services.dart';
import '../textfields/onboarding_dropdown_field.dart';

class FreelancerFilterBottomsheet extends StatefulWidget {
  final List<String>? initialSkills;
  final String? initialCountry;
  final int? initialMaxRate;

  const FreelancerFilterBottomsheet({
    super.key,
    this.initialSkills,
    this.initialCountry,
    this.initialMaxRate,
  });

  @override
  State<FreelancerFilterBottomsheet> createState() =>
      _FreelancerFilterBottomsheetState();
}

class _FreelancerFilterBottomsheetState
    extends State<FreelancerFilterBottomsheet> {

  late final Future<FreelancerFilterResponse?> _filtersFuture;

  @override
  void initState() {
    super.initState();
    _filtersFuture = FreelancerFilterServices.fetchFilters();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Color(0xFFF6F4F1),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: FutureBuilder<FreelancerFilterResponse?>(
          future: _filtersFuture, // ✅ cached future
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data == null) {
              return const Center(child: Text("Failed to load filters"));
            }

            return _FilterContent(
              filters: snapshot.data!,
              initialSkills: widget.initialSkills,
              initialCountry: widget.initialCountry,
              initialMaxRate: widget.initialMaxRate,
            );
          },
        ),
      ),
    );
  }
}

class _FilterContent extends StatefulWidget {
  final FreelancerFilterResponse filters;
  final List<String>? initialSkills;
  final String? initialCountry;
  final int? initialMaxRate;

  const _FilterContent({
    required this.filters,
    this.initialSkills,
    this.initialCountry,
    this.initialMaxRate,
  });

  @override
  State<_FilterContent> createState() => _FilterContentState();
}

class _FilterContentState extends State<_FilterContent> {
  List<String> selectedSkillKeys = [];
  String? selectedCountry;
  double maxRate = 0;

  late final List<String> skillKeys =
  widget.filters.allSkills.map((e) => e.key).toList();

  late final Map<String, String> countryNameToCode = {
    for (var c in widget.filters.allLocation) c.name: c.code,
  };

  late final Map<String, String> countryCodeToName = {
    for (var c in widget.filters.allLocation) c.code: c.name,
  };

  late final List<String> countryNames = countryNameToCode.keys.toList();


  final LayerLink _skillLayerLink = LayerLink();
  OverlayEntry? _skillOverlayEntry;

  final TextEditingController skillController = TextEditingController();
  final FocusNode skillFocusNode = FocusNode();

  late List<String> filteredSkills;

  final LayerLink _countryLayerLink = LayerLink();
  OverlayEntry? _countryOverlayEntry;

  final TextEditingController countryController = TextEditingController();
  final FocusNode countryFocusNode = FocusNode();

  late List<String> filteredCountries;

  @override
  void initState() {
    super.initState();

    selectedSkillKeys = List<String>.from(widget.initialSkills ?? []);

    if (widget.initialCountry != null) {
      selectedCountry = countryCodeToName[widget.initialCountry];
      countryController.text = selectedCountry ?? "";
    }

    maxRate = (widget.initialMaxRate ??
        widget.filters.maxHourlyRate)
        .toDouble();

    filteredSkills = skillKeys;
    filteredCountries = countryNames;
  }


  @override
  void dispose() {
    _skillOverlayEntry?.remove();
    _countryOverlayEntry?.remove();

    skillController.dispose();
    skillFocusNode.dispose();
    countryController.dispose();
    countryFocusNode.dispose();

    super.dispose();
  }

  void _resetFiltersAndClose() {
    // Return reset filter values and close the bottomsheet
    Navigator.pop(context, {
      "skills": [], // Empty skills list
      "country": null, // No country selected
      "max_rate": widget.filters.maxHourlyRate, // Reset to max rate
    });
  }

  void _resetFiltersWithoutClosing() {
    // Only reset UI state without closing (for the title reset button)
    setState(() {
      selectedSkillKeys.clear();
      selectedCountry = null;
      countryController.clear();
      maxRate = widget.filters.maxHourlyRate.toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Title Row with Reset Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Filter Freelancers",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: _resetFiltersWithoutClosing,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  foregroundColor: Colors.red,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh, size: 16),
                    SizedBox(width: 4),
                    Text(
                      "Reset",
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 2),

          // 🔹 Selected Skills Chips
          SizedBox(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: selectedSkillKeys.map((skill) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(
                      label: Text(skill),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        setState(() {
                          selectedSkillKeys.remove(skill);
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // 🔹 Add Skill Dropdown
          skillSearchField(),

          const SizedBox(height: 15),

          // 🔹 Country Dropdown
          countrySearchField(),

          const SizedBox(height: 20),

          // 🔹 Rate Slider
          const Text(
            "Max Hourly Rate",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),

          Slider(
            min: 0,
            max: widget.filters.maxHourlyRate.toDouble(),
            divisions: 40,
            activeColor: Color(0xFF64BE43),
            value: maxRate,
            label: maxRate.round().toString(),
            onChanged: (v) => setState(() => maxRate = v),
          ),

          // Rate value display
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "\$0",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),

              Text(
                "\$${widget.filters.maxHourlyRate}",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
            ],
          ),

          const Spacer(),

          // 🔹 Apply & Reset Buttons Row
          Row(
            children: [
              // Apply Button
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF64BE43),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(context, {
                        "skills": selectedSkillKeys,
                        "country": selectedCountry != null 
                            ? countryNameToCode[selectedCountry]
                            : null,
                        "max_rate": maxRate.round(),
                      });
                    },
                    child: const Text(
                      "Apply Filters",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget skillSearchField() {
    return Builder(
      builder: (fieldContext) => CompositedTransformTarget(
        link: _skillLayerLink,
        child: TextField(
          controller: skillController,
          focusNode: skillFocusNode,
          decoration: InputDecoration(
            hintText: "Add Skill",
            hintStyle: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600),
            suffixIcon:
            const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 24),
            filled: true,
            fillColor: Colors.transparent,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Colors.black12),
            ),
          ),
          onTap: () {
            _filterSkills(skillController.text);
            _showSkillDropdown(fieldContext);
          },
          onChanged: (value) {
            _filterSkills(value);
            _showSkillDropdown(fieldContext);
          },
        ),
      ),
    );
  }
  void _filterSkills(String query) {
    setState(() {
      filteredSkills = skillKeys
          .where((s) =>
      !selectedSkillKeys.contains(s) &&
          s.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }
  void _showSkillDropdown(BuildContext context) {
    _skillOverlayEntry?.remove();
    _skillOverlayEntry = null;

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _skillOverlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // 👇 This detects outside taps
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                _skillOverlayEntry?.remove();
                _skillOverlayEntry = null;
                FocusScope.of(context).unfocus();
              },
              behavior: HitTestBehavior.translucent,
              child: Container(),
            ),
          ),

          // 👇 Your dropdown
          Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _skillLayerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 6),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: filteredSkills.length,
                    itemBuilder: (context, index) {
                      final skill = filteredSkills[index];
                      return ListTile(
                        title: Text(skill),
                        onTap: () {
                          setState(() {
                            selectedSkillKeys.add(skill);
                          });

                          skillController.clear();
                          _skillOverlayEntry?.remove();
                          _skillOverlayEntry = null;
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_skillOverlayEntry!);
  }

  Widget countrySearchField() {
    return Builder(
      builder: (fieldContext) => CompositedTransformTarget(
        link: _countryLayerLink,
        child: TextField(
          controller: countryController,
          focusNode: countryFocusNode,
          decoration: InputDecoration(
            hintText: "Select Country",
            hintStyle: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600),
            suffixIcon:
            const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 24),
            filled: true,
            fillColor: Colors.transparent,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Colors.black12),
            ),
          ),
          readOnly: false, // 👈 important (allows typing)
          onTap: () {
            _filterCountries(countryController.text);
            _showCountryDropdown(fieldContext);
          },
          onChanged: (value) {
            _filterCountries(value);
            _showCountryDropdown(fieldContext);
          },
        ),
      ),
    );
  }
  void _filterCountries(String query) {
    setState(() {
      filteredCountries = countryNames
          .where((c) =>
          c.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }
  void _showCountryDropdown(BuildContext context) {
    _countryOverlayEntry?.remove();
    _countryOverlayEntry = null;

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _countryOverlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // 👇 Detect outside tap
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                _countryOverlayEntry?.remove();
                _countryOverlayEntry = null;
                FocusScope.of(context).unfocus();
              },
              behavior: HitTestBehavior.translucent,
              child: Container(),
            ),
          ),

          // 👇 Dropdown UI
          Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _countryLayerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 6),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: filteredCountries.length,
                    itemBuilder: (context, index) {
                      final country = filteredCountries[index];
                      return ListTile(
                        title: Text(country),
                        onTap: () {
                          setState(() {
                            selectedCountry = country;
                            countryController.text = country;
                          });

                          _countryOverlayEntry?.remove();
                          _countryOverlayEntry = null;
                          FocusScope.of(context).unfocus();
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_countryOverlayEntry!);
  }

}