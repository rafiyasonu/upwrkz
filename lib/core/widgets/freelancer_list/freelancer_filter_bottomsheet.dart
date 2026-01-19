import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../features/freelancer_list/data/models/freelancer_filter_model.dart';
import '../textfields/onboarding_dropdown_field.dart';

class FreelancerFilterBottomsheet extends StatefulWidget {
  final FreelancerFilterResponse filters;

  const FreelancerFilterBottomsheet({
    super.key,
    required this.filters,
  });

  @override
  State<FreelancerFilterBottomsheet> createState() =>
      _FreelancerFilterBottomsheetState();
}

class _FreelancerFilterBottomsheetState
    extends State<FreelancerFilterBottomsheet> {

  String? selectedSkillKey;
  String? selectedCountry;
  double maxRate = 0;
  late final List<String> skillKeys =
  widget.filters.allSkills.map((e) => e.key).toList();
  late final List<String> countryCodes =
  widget.filters.allLocation.map((e) => e.name).toList();

  @override
  void initState() {
    super.initState();
    maxRate = widget.filters.maxHourlyRate.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// -------- Title --------
            const Text(
              "Filter Freelancers",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            /// -------- Skill Dropdown --------

            // DropdownButtonFormField<String>(
            //   hint: const Text("Select Skill"),
            //   value: selectedSkillKey,
            //   items: widget.filters.allSkills.map((skill) {
            //     return DropdownMenuItem<String>(
            //       value: skill.key,     // skill_key
            //       child: Text(skill.name),
            //     );
            //   }).toList(),
            //   onChanged: (value) {
            //     setState(() => selectedSkillKey = value);
            //   },
            // ),
            const SizedBox(height: 10),
            OnboardingDropdownField(
              value: selectedSkillKey,
              hintText: "Select Skill",
              items: skillKeys,
              onChanged: (value) {
                setState(() {
                  selectedSkillKey = value!;
                });
              },
            ),

            const SizedBox(height: 15),

            /// -------- Location Dropdown --------

            OnboardingDropdownField(
              value: selectedCountry,
              hintText: "Select Country",
              items: countryCodes,
              onChanged: (value) {
                setState(() {
                  selectedCountry = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            /// -------- Hourly Rate --------
            const Text(
              "Max Hourly Rate",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),

            Slider(
              min: 0,
              max: widget.filters.maxHourlyRate.toDouble(),
              divisions: 20,
              activeColor: AppColors.primary,
              value: maxRate,
              label: maxRate.round().toString(),
              onChanged: (value) {
                setState(() => maxRate = value);
              },
            ),

            const SizedBox(height: 24),

            /// -------- Apply Button --------
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, {
                    "skill": selectedSkillKey,
                    "country": selectedCountry,
                    "max_rate": maxRate.round(),
                  });
                },
                child: const Text("Apply Filters"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
