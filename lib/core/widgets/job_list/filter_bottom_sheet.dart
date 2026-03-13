import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../features/job_list/data/models/job_filter_model.dart';
import '../../../features/job_list/services/job_filter_service.dart';

class FilterBottomSheet extends StatefulWidget {
  final Map<String, dynamic>? initialFilters;

  const FilterBottomSheet({
    super.key,
    this.initialFilters,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  bool _ignoreInitialFilters = false;
  bool _initialFiltersApplied = false;
  static const double _dropdownHeight = 200;
  static const Color _dropdownBg = Colors.white;
  bool isMaxChanged = false;
  late Future<JobFilterResponse?> _filtersFuture;
  JobFilterResponse? filters;

  /// Selected values
  Category? selectedCategory;
  SubCategory? selectedSubCategory;
  ExperienceLevel? selectedExperience;
  SimpleOption? selectedPaymentType;
  SimpleOption? selectedJobType;

  double minBudget = 0;
  double maxBudget = 10000;

  /// Controllers
  final categoryCtrl = TextEditingController();
  final specialityCtrl = TextEditingController();
  final experienceCtrl = TextEditingController();
  final paymentCtrl = TextEditingController();
  final jobTypeCtrl = TextEditingController();

  /// Overlay helpers
  final _categoryLink = LayerLink();
  final _specialityLink = LayerLink();
  final _experienceLink = LayerLink();
  final _paymentLink = LayerLink();
  final _jobTypeLink = LayerLink();

  OverlayEntry? _overlayEntry;

  /// Filtered lists for search
  List<Category> filteredCategories = [];
  List<SubCategory> filteredSubCategories = [];
  List<ExperienceLevel> filteredExperienceLevels = [];
  List<SimpleOption> filteredPaymentTypes = [];
  List<SimpleOption> filteredJobTypes = [];

  @override
  void initState() {
    super.initState();
    _filtersFuture = JobFilterService.fetchFilters();

    final f = widget.initialFilters;
    if (f == null) return;

    minBudget = (f["min"] ?? 0).toDouble();
    maxBudget = (f["max"] ?? 10000).toDouble();
    isMaxChanged = f.containsKey("max");
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    categoryCtrl.dispose();
    specialityCtrl.dispose();
    experienceCtrl.dispose();
    paymentCtrl.dispose();
    jobTypeCtrl.dispose();
    super.dispose();
  }

  void _resetAllFilters() {
    setState(() {
      _ignoreInitialFilters = true; // 🚨 stop re-prefill
      _initialFiltersApplied = false;

      selectedCategory = null;
      selectedSubCategory = null;
      selectedExperience = null;
      selectedPaymentType = null;
      selectedJobType = null;

      minBudget = 0;
      maxBudget = 10000;
      isMaxChanged = false;

      categoryCtrl.clear();
      specialityCtrl.clear();
      experienceCtrl.clear();
      paymentCtrl.clear();
      jobTypeCtrl.clear();

      filteredCategories = filters?.categories ?? [];
      filteredSubCategories = [];
      filteredExperienceLevels = filters?.experienceLevels ?? [];
      filteredPaymentTypes = filters?.hourlyTypes ?? [];
      filteredJobTypes = filters?.jobTypes ?? [];
    });
  }

  void _resetAndClose() {
    // Create empty filters and close
    final Map<String, dynamic> emptyFilters = {
      "category": null,
      "sub_category": null,
      "experience_level": null,
      "is_hourly": null,
      "job_type": null,
      "min": 0,
      "max": null, // Send null to indicate no max filter
    };

    Navigator.pop(context, emptyFilters);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85, // Increased height for scroll
        decoration: const BoxDecoration(
          color: Color(0xFFF6F4F1),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: FutureBuilder<JobFilterResponse?>(
          future: _filtersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data == null) {
              return const Center(child: Text("Failed to load filters"));
            }

            filters ??= snapshot.data!;

            // Initialize filtered lists if empty
            if (filteredCategories.isEmpty) {
              filteredCategories = filters!.categories;
            }
            if (filteredExperienceLevels.isEmpty) {
              filteredExperienceLevels = filters!.experienceLevels;
            }
            if (filteredPaymentTypes.isEmpty) {
              filteredPaymentTypes = filters!.hourlyTypes;
            }
            if (filteredJobTypes.isEmpty) {
              filteredJobTypes = filters!.jobTypes;
            }

            if (widget.initialFilters != null &&
                !_initialFiltersApplied &&
                !_ignoreInitialFilters) {
              final f = widget.initialFilters!;

              // -------- CATEGORY --------
              if (f["category"] != null) {
                selectedCategory = filters!.categories
                    .firstWhere((c) => c.id == f["category"]);
                categoryCtrl.text = selectedCategory!.name;
              }

              // -------- SUB CATEGORY --------
              if (f["sub_category"] != null) {
                selectedSubCategory = selectedCategory?.subCategories
                    .firstWhere((s) => s.id == f["sub_category"]);
                specialityCtrl.text = selectedSubCategory?.name ?? "";
              }

              // -------- EXPERIENCE --------
              if (f["experience_level"] != null) {
                selectedExperience = filters!.experienceLevels
                    .firstWhere((e) => e.id == f["experience_level"]);
                experienceCtrl.text = selectedExperience!.name;
              }

              // -------- PAYMENT TYPE --------
              if (f["is_hourly"] != null) {
                final value = f["is_hourly"].toString();

                selectedPaymentType = filters!.hourlyTypes.firstWhere(
                      (p) => p.value.toString() == value,
                  orElse: () => filters!.hourlyTypes.first,
                );

                paymentCtrl.text = selectedPaymentType!.name;
              }

              // -------- JOB TYPE --------
              if (f["job_type"] != null) {
                selectedJobType = filters!.jobTypes
                    .firstWhere((j) => j.value == f["job_type"]);
                jobTypeCtrl.text = selectedJobType!.name;
              }

              _initialFiltersApplied = true; // 🔥 IMPORTANT
            }


            return _buildContent(context);
          },
        ),
      ),
    );
  }

  /// -------------------- SEARCH FIELD --------------------

  Widget _searchField({
    required TextEditingController controller,
    required String hint,
    required LayerLink link,
    required VoidCallback onTap,
    required ValueChanged<String> onChanged,
    bool enabled = true,
  }) {
    return CompositedTransformTarget(
      link: link,
      child: SizedBox(
        height: 44,
        child: TextField(
          controller: controller,
          enabled: enabled,
          readOnly: true, // behaves like dropdown
          decoration: InputDecoration(
            hintText: enabled ? hint : "Select category first",
            hintStyle: TextStyle(
              color: Colors.black54,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),

            filled: true,
            fillColor: enabled ? Colors.transparent : const Color(0xFFF0F0F0),

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),

            suffixIcon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.grey.shade500,
              size: 20,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),

            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
          ),

          onTap: enabled
              ? () {
            onTap();
            controller.selection = TextSelection(
              baseOffset: 0,
              extentOffset: controller.text.length,
            );
          }
              : null,

          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {bool enabled = true}) {
    return InputDecoration(
      hintText: enabled ? hint : "Select category first",
      filled: true,
      fillColor: enabled ? Colors.white : Colors.grey.shade100,
      suffixIcon: Icon(Icons.arrow_drop_down,
          color: enabled ? Colors.grey : Colors.grey.shade400),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.black12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.black12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.black12),
      ),
    );
  }

  /// -------------------- FILTER LOGIC --------------------

  void _filterCategories(String q) {
    setState(() {
      filteredCategories = filters!.categories
          .where((c) => c.name.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
    _showCategoryDropdown();
  }

  void _filterSubCategories(String q) {
    if (selectedCategory == null) return;
    setState(() {
      filteredSubCategories = selectedCategory!.subCategories
          .where((s) => s.name.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
    _showSubCategoryDropdown();
  }

  void _filterExperience(String q) {
    setState(() {
      filteredExperienceLevels = filters!.experienceLevels
          .where((e) => e.name.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
    _showExperienceDropdown();
  }

  void _filterPayment(String q) {
    setState(() {
      filteredPaymentTypes = filters!.hourlyTypes
          .where((e) => e.name.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
    _showPaymentDropdown();
  }

  void _filterJobType(String q) {
    setState(() {
      filteredJobTypes = filters!.jobTypes
          .where((e) => e.name.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
    _showJobTypeDropdown();
  }

  /// -------------------- DROPDOWNS WITH SEARCH --------------------

  void _showCategoryDropdown() {
    if (filteredCategories.isEmpty) {
      filteredCategories = filters!.categories;
    }

    _showOverlayWithSearch<Category>(
      _categoryLink,
      filteredCategories,
      (item) {
        setState(() {
          selectedCategory = item;
          categoryCtrl.text = item.name;
          selectedSubCategory = null;
          specialityCtrl.clear();
          filteredSubCategories = [];
        });
      },
      "Search Category",
      _filterCategories,
    );
  }

  void _showSubCategoryDropdown() {
    if (selectedCategory == null) return;

    if (filteredSubCategories.isEmpty) {
      filteredSubCategories = selectedCategory!.subCategories;
    }

    _showOverlayWithSearch<SubCategory>(
      _specialityLink,
      filteredSubCategories,
      (item) {
        setState(() {
          selectedSubCategory = item;
          specialityCtrl.text = item.name;
        });
      },
      "Search Speciality",
      _filterSubCategories,
    );
  }

  void _showExperienceDropdown() {
    if (filteredExperienceLevels.isEmpty) {
      filteredExperienceLevels = filters!.experienceLevels;
    }

    _showOverlayWithSearch<ExperienceLevel>(
      _experienceLink,
      filteredExperienceLevels,
      (item) {
        setState(() {
          selectedExperience = item;
          experienceCtrl.text = item.name;
        });
      },
      "Search Experience Level",
      _filterExperience,
    );
  }

  void _showPaymentDropdown() {
    if (filteredPaymentTypes.isEmpty) {
      filteredPaymentTypes = filters!.hourlyTypes;
    }

    _showOverlayWithSearch<SimpleOption>(
      _paymentLink,
      filteredPaymentTypes,
      (item) {
        setState(() {
          selectedPaymentType = item;
          paymentCtrl.text = item.name;
        });
      },
      "Search Payment Type",
      _filterPayment,
    );
  }

  void _showJobTypeDropdown() {
    if (filteredJobTypes.isEmpty) {
      filteredJobTypes = filters!.jobTypes;
    }

    _showOverlayWithSearch<SimpleOption>(
      _jobTypeLink,
      filteredJobTypes,
      (item) {
        setState(() {
          selectedJobType = item;
          jobTypeCtrl.text = item.name;
        });
      },
      "Search Job Type",
      _filterJobType,
    );
  }

  /// -------------------- OVERLAY WITH SEARCH --------------------
  void _showOverlayWithSearch<T>(
    LayerLink link,
    List<T> items,
    Function(T) onSelect,
    String searchHint,
    Function(String) onSearch,
  ) {
    _overlayEntry?.remove();

    final overlay = Overlay.of(context);
    final searchController = TextEditingController();

    // Create initial filtered list
    List<T> currentFilteredItems = List.from(items);

    _overlayEntry = OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          _overlayEntry?.remove();
          _overlayEntry = null;
        },
        child: Stack(
          children: [
            // Background dim
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.2),
              ),
            ),
            Positioned(
              width: 330, // Fixed width for dropdown
              child: CompositedTransformFollower(
                link: link,
                showWhenUnlinked: false,
                offset: const Offset(0, 52),
                child: Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _dropdownBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    constraints: BoxConstraints(
                      maxHeight: _dropdownHeight,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        // Items list
                        Expanded(
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: currentFilteredItems.length,
                            itemBuilder: (_, i) {
                              final item = currentFilteredItems[i];
                              return ListTile(
                                title: Text((item as dynamic).name),
                                onTap: () {
                                  onSelect(item);
                                  _overlayEntry?.remove();
                                  _overlayEntry = null;
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    overlay.insert(_overlayEntry!);

    // Clean up search controller when overlay is removed
    _overlayEntry?.addListener(() {
      if (!_overlayEntry!.mounted) {
        searchController.dispose();
      }
    });
  }

  /// -------------------- UI --------------------

  Widget _buildContent(BuildContext context) {

    int appliedCount = [
      selectedCategory,
      selectedSubCategory,
      selectedExperience,
      selectedPaymentType,
      selectedJobType
    ].where((e) => e != null).length;
// Count hourly rate filter
    if (minBudget > 0 || isMaxChanged) {
      appliedCount++;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// drag handle
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          const SizedBox(height: 14),

          /// HEADER
          Row(
            children: [
              const Text(
                "Filter Jobs",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),

              /// filter count badge
              if (appliedCount > 0)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.black12)
                  ),
                  child: Text(
                    "$appliedCount Filters Applied",
                    style: const TextStyle(
                      color: Color(0xFF64BE43),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
            ],
          ),

          const SizedBox(height: 18),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// CATEGORY
                  _searchField(
                    controller: categoryCtrl,
                    hint: "Select Job Category",
                    link: _categoryLink,
                    onTap: _showCategoryDropdown,
                    onChanged: _filterCategories,
                  ),

                  const SizedBox(height: 12),

                  /// SPECIALITY
                  _searchField(
                    controller: specialityCtrl,
                    hint: "Select Speciality",
                    link: _specialityLink,
                    enabled: selectedCategory != null,
                    onTap: _showSubCategoryDropdown,
                    onChanged: _filterSubCategories,
                  ),

                  const SizedBox(height: 20),

                  /// EXPERIENCE
                  const Text(
                    "Select Experience",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: filters!.experienceLevels.map((exp) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _experienceCard(
                            exp,
                            selectedExperience?.id == exp.id,
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 22),

                  /// PAYMENT TYPE
                  const Text(
                    "Payment Type",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: filters!.hourlyTypes.map((p) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: _paymentChip(
                            p,
                            selectedPaymentType?.value == p.value,
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 18),

                  /// JOB TYPE
                  _searchField(
                    controller: jobTypeCtrl,
                    hint: "Select Job Type",
                    link: _jobTypeLink,
                    onTap: _showJobTypeDropdown,
                    onChanged: _filterJobType,
                  ),

                  const SizedBox(height: 20),

                  /// HOURLY RATE
                  const Text(
                    "Hourly Rate",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 10),

                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 6,

                      activeTrackColor: const Color(0xFF64BE43),
                      inactiveTrackColor: Colors.white70,

                      overlayShape: SliderComponentShape.noOverlay,

                      rangeThumbShape: const RoundRangeSliderThumbShape(
                        enabledThumbRadius: 10,
                      ),

                      thumbColor: Colors.white,

                      rangeTrackShape: const RoundedRectRangeSliderTrackShape(),

                    ),
                    child: RangeSlider(
                      min: 0,
                      max: 10000,
                      values: RangeValues(minBudget, maxBudget),
                      onChanged: (v) {
                        setState(() {
                          minBudget = v.start;
                          maxBudget = v.end;
                          isMaxChanged = true;
                        });
                      },
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("\$${minBudget.round()}"),
                      Text("\$${maxBudget.round()}"),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          /// BUTTONS
          Row(
            children: [

              /// RESET
              Expanded(
                child: GestureDetector(
                  onTap: _resetAllFilters,
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: Color(0xFFEDEEED),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Center(
                      child: Text(
                        "Reset",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              /// APPLY
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF64BE43),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () {

                      final Map<String, dynamic> filters = {
                        "category": selectedCategory?.id,
                        "sub_category": selectedSubCategory?.id,
                        "experience_level": selectedExperience?.id,
                        "is_hourly": selectedPaymentType?.value,
                        "job_type": selectedJobType?.value,
                        "min": minBudget.round(),
                      };
                      if (isMaxChanged) {
                        filters["max"] = maxBudget.round();
                      }

                      Navigator.pop(context, filters);
                    },
                    child: const Text(
                      "Apply Filters",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _experienceCard(ExperienceLevel exp, bool selected) {

    IconData icon;

    if (exp.name == "Beginner") {
      icon = Icons.trending_up;
    } else if (exp.name == "Intermediate") {
      icon = Icons.flash_on;
    } else {
      icon = Icons.workspace_premium;
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedExperience = exp;
        });
      },
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF9EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? Color(0xFF64BE43): Colors.grey.shade300,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(
              icon,
              size: 20,
              color: selected ? Color(0xFF64BE43) : Colors.grey,
            ),

            const SizedBox(height: 4),

            Text(
              exp.name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: selected ? Color(0xFF64BE43) : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentChip(SimpleOption option, bool selected) {

    IconData icon =
    option.name == "Hourly" ? Icons.access_time : Icons.calendar_today;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPaymentType = option;
        });
      },
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF9EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? Color(0xFF64BE43) : Colors.grey.shade300,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(
              icon,
              size: 18,
              color: selected ? Color(0xFF64BE43) : Colors.grey,
            ),

            const SizedBox(width: 6),

            Text(
              option.name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: selected ? Color(0xFF64BE43) : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

}