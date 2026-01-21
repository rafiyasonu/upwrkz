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

  /// Filtered lists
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

  @override
  Widget build(BuildContext context) {
    final sheetHeight = MediaQuery.of(context).size.height * 0.7;

    return SafeArea(
      child: Container(
        height: sheetHeight,
        decoration: const BoxDecoration(
          color: AppColors.backgroundColor,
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

            // filteredCategories = filteredCategories.isEmpty
            //     ? filters!.categories
            //     : filteredCategories;
            //
            // filteredExperienceLevels = filteredExperienceLevels.isEmpty
            //     ? filters!.experienceLevels
            //     : filteredExperienceLevels;
            //
            // filteredPaymentTypes = filteredPaymentTypes.isEmpty
            //     ? filters!.hourlyTypes
            //     : filteredPaymentTypes;
            //
            // filteredJobTypes = filteredJobTypes.isEmpty
            //     ? filters!.jobTypes
            //     : filteredJobTypes;

            if (widget.initialFilters != null) {
              final f = widget.initialFilters!;

              // -------- CATEGORY --------
              if (f["category"] != null && selectedCategory == null) {
                selectedCategory = filters!.categories
                    .firstWhere((c) => c.id == f["category"]);
                categoryCtrl.text = selectedCategory!.name;
              }

              // -------- SUB CATEGORY --------
              if (f["sub_category"] != null && selectedSubCategory == null) {
                selectedSubCategory = selectedCategory?.subCategories
                    .firstWhere((s) => s.id == f["sub_category"]);
                specialityCtrl.text = selectedSubCategory!.name;
              }

              // -------- EXPERIENCE --------
              if (f["experience_level"] != null && selectedExperience == null) {
                selectedExperience = filters!.experienceLevels
                    .firstWhere((e) => e.id == f["experience_level"]);
                experienceCtrl.text = selectedExperience!.name;
              }

              // -------- PAYMENT TYPE --------
              if (f["is_hourly"] != null && selectedPaymentType == null) {
                selectedPaymentType = filters!.hourlyTypes
                    .firstWhere((p) => p.value == f["is_hourly"]);
                paymentCtrl.text = selectedPaymentType!.name;
              }

              // -------- JOB TYPE --------
              if (f["job_type"] != null && selectedJobType == null) {
                selectedJobType = filters!.jobTypes
                    .firstWhere((j) => j.value == f["job_type"]);
                jobTypeCtrl.text = selectedJobType!.name;
              }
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
      child: TextField(
        controller: controller,
        enabled: enabled,
        decoration: _inputDecoration(hint, enabled: enabled),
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
    filteredCategories = filters!.categories
        .where((c) => c.name.toLowerCase().contains(q.toLowerCase()))
        .toList();
    _showCategoryDropdown();
  }

  void _filterSubCategories(String q) {
    if (selectedCategory == null) return;
    filteredSubCategories = selectedCategory!.subCategories
        .where((s) => s.name.toLowerCase().contains(q.toLowerCase()))
        .toList();
    _showSubCategoryDropdown();
  }

  void _filterExperience(String q) {
    filteredExperienceLevels = filters!.experienceLevels
        .where((e) => e.name.toLowerCase().contains(q.toLowerCase()))
        .toList();
    _showExperienceDropdown();
  }

  void _filterPayment(String q) {
    filteredPaymentTypes = filters!.hourlyTypes
        .where((e) => e.name.toLowerCase().contains(q.toLowerCase()))
        .toList();
    _showPaymentDropdown();
  }

  void _filterJobType(String q) {
    filteredJobTypes = filters!.jobTypes
        .where((e) => e.name.toLowerCase().contains(q.toLowerCase()))
        .toList();
    _showJobTypeDropdown();
  }

  /// -------------------- DROPDOWNS --------------------

  void _showCategoryDropdown() {
    filteredCategories = filters!.categories; // ✅ ADD THIS

    _showOverlay<Category>(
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
    );
  }

  void _showSubCategoryDropdown() {
    if (selectedCategory == null) return;

    filteredSubCategories = selectedCategory!.subCategories; // ✅ FORCE LOAD

    _showOverlay<SubCategory>(
      _specialityLink,
      filteredSubCategories,
          (item) {
        setState(() {
          selectedSubCategory = item;
          specialityCtrl.text = item.name;
        });
      },
    );
  }

  void _showExperienceDropdown() {
    filteredExperienceLevels = filters!.experienceLevels; // ✅ ADD

    _showOverlay<ExperienceLevel>(
      _experienceLink,
      filteredExperienceLevels,
          (item) {
        setState(() {
          selectedExperience = item;
          experienceCtrl.text = item.name;
        });
      },
    );
  }

  void _showPaymentDropdown() {
    filteredPaymentTypes = filters!.hourlyTypes; // ✅ ADD

    _showOverlay<SimpleOption>(
      _paymentLink,
      filteredPaymentTypes,
          (item) {
        setState(() {
          selectedPaymentType = item;
          paymentCtrl.text = item.name;
        });
      },
    );
  }

  void _showJobTypeDropdown() {
    filteredJobTypes = filters!.jobTypes; // ✅ ADD

    _showOverlay<SimpleOption>(
      _jobTypeLink,
      filteredJobTypes,
          (item) {
        setState(() {
          selectedJobType = item;
          jobTypeCtrl.text = item.name;
        });
      },
    );
  }

  /// -------------------- OVERLAY --------------------
  void _showOverlay<T>(
      LayerLink link,
      List<T> items,
      Function(T) onSelect,
      ) {
    _overlayEntry?.remove();

    final overlay = Overlay.of(context);
    final screenHeight = MediaQuery.of(context).size.height;

    _overlayEntry = OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          _overlayEntry?.remove();
          _overlayEntry = null;
        },
        child: Stack(
          children: [
            Positioned(
              width: link.leaderSize?.width,
              child: CompositedTransformFollower(
                link: link,
                showWhenUnlinked: false,
                offset: const Offset(0, 52),
                child: Material(
                  elevation: 6,
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: _dropdownHeight, // ✅ HARD LIMIT
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _dropdownBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final item = items[i];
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
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  /// -------------------- UI --------------------

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Filter Jobs",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),

          _searchField(
            controller: categoryCtrl,
            hint: "Select Category",
            link: _categoryLink,
            onTap: _showCategoryDropdown,
            onChanged: _filterCategories,
          ),

          const SizedBox(height: 12),

          _searchField(
            controller: specialityCtrl,
            hint: "Select Speciality",
            link: _specialityLink,
            enabled: selectedCategory != null,
            onTap: _showSubCategoryDropdown,
            onChanged: _filterSubCategories,
          ),

          const SizedBox(height: 12),

          _searchField(
            controller: experienceCtrl,
            hint: "Experience Level",
            link: _experienceLink,
            onTap: _showExperienceDropdown,
            onChanged: _filterExperience,
          ),

          const SizedBox(height: 12),

          _searchField(
            controller: paymentCtrl,
            hint: "Payment Type",
            link: _paymentLink,
            onTap: _showPaymentDropdown,
            onChanged: _filterPayment,
          ),

          const SizedBox(height: 12),

          _searchField(
            controller: jobTypeCtrl,
            hint: "Job Type",
            link: _jobTypeLink,
            onTap: _showJobTypeDropdown,
            onChanged: _filterJobType,
          ),

          const SizedBox(height: 20),

          const Text("Budget Range",
              style: TextStyle(fontWeight: FontWeight.w600)),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("₹${minBudget.round()}",
                  style: const TextStyle(fontSize: 12)),
              Text("₹${maxBudget.round()}",
                  style: const TextStyle(fontSize: 12)),
            ],
          ),

          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              overlayShape: SliderComponentShape.noOverlay,
              rangeThumbShape:
              const RoundRangeSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: RangeSlider(
              min: 0,
              max: 10000,
              values: RangeValues(minBudget, maxBudget),
              activeColor: AppColors.primary,
              onChanged: (v) {
                setState(() {
                  minBudget = v.start;
                  maxBudget = v.end;
                  isMaxChanged = true; // ✅ USER TOUCHED SLIDER
                });
              },
            ),
          ),

          const Spacer(),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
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

                // ✅ SEND MAX ONLY IF USER CHANGED IT
                if (isMaxChanged) {
                  filters["max"] = maxBudget.round();
                }

                Navigator.pop(context, filters);
              },
              child: const Text(
                "Apply Filters",
                style:
                TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}