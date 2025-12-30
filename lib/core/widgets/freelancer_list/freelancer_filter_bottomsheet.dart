import 'package:flutter/material.dart';
import '../../../features/freelancer_list/data/models/freelancer_filter_model.dart';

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

  @override
  void initState() {
    super.initState();
    maxRate = widget.filters.maxHourlyRate.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// -------- Title --------
            const Text(
              "Filter Freelancers",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            /// -------- Skill Dropdown --------
            const Text(
              "Skill",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              hint: const Text("Select Skill"),
              value: selectedSkillKey,
              items: widget.filters.allSkills.map((skill) {
                return DropdownMenuItem<String>(
                  value: skill.key,     // skill_key
                  child: Text(skill.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedSkillKey = value);
              },
            ),

            const SizedBox(height: 20),

            /// -------- Location Dropdown --------
            const Text(
              "Location",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              isExpanded: true, // ⭐ IMPORTANT
              hint: const Text("Select Country"),
              value: selectedCountry,
              items: widget.filters.allLocation.map((loc) {
                return DropdownMenuItem<String>(
                  value: loc.shortCode,
                  child: Text(
                    loc.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedCountry = value);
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
