import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../features/freelancer_list/data/models/freelancer_filter_model.dart';
import '../../../features/freelancer_list/services/freelancer_filter_services.dart';
import '../textfields/onboarding_dropdown_field.dart';

class FreelancerFilterBottomsheet extends StatelessWidget {
  const FreelancerFilterBottomsheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (_, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: FutureBuilder<FreelancerFilterResponse?>(
              future: FreelancerFilterServices.fetchFilters(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (!snapshot.hasData || snapshot.data == null) {
                  return const Center(
                    child: Text("Failed to load filters"),
                  );
                }

                return _FilterContent(
                  filters: snapshot.data!,
                  scrollController: scrollController,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _FilterContent extends StatefulWidget {
  final FreelancerFilterResponse filters;
  final ScrollController scrollController;

  const _FilterContent({
    required this.filters,
    required this.scrollController,
  });

  @override
  State<_FilterContent> createState() => _FilterContentState();
}

class _FilterContentState extends State<_FilterContent> {
  String? selectedSkillKey;
  String? selectedCountry;
  double maxRate = 0;

  late final List<String> skillKeys =
  widget.filters.allSkills.map((e) => e.key).toList();

  late final Map<String, String> countryNameToCode = {
    for (var c in widget.filters.allLocation) c.name: c.code,
  };

  late final List<String> countryNames = countryNameToCode.keys.toList();

  @override
  void initState() {
    super.initState();
    maxRate = widget.filters.maxHourlyRate.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Filter Freelancers",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          OnboardingDropdownField(
            value: selectedSkillKey,
            hintText: "Select Skill",
            items: skillKeys,
            onChanged: (v) => setState(() => selectedSkillKey = v),
          ),

          const SizedBox(height: 15),

          OnboardingDropdownField(
            value: selectedCountry,
            hintText: "Select Country",
            items: countryNames,
            onChanged: (v) => setState(() => selectedCountry = v),
          ),

          const SizedBox(height: 20),

          const Text(
            "Max Hourly Rate",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),

          Slider(
            min: 0,
            max: widget.filters.maxHourlyRate.toDouble(),
            divisions: 40,
            activeColor: AppColors.primary,
            value: maxRate,
            label: maxRate.round().toString(),
            onChanged: (v) => setState(() => maxRate = v),
          ),

          const SizedBox(height: 135),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, {
                  "skill": selectedSkillKey,
                  "country": countryNameToCode[selectedCountry],
                  "max_rate": maxRate.round(),
                });
              },
              child: const Text(
                "Apply Filters",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
