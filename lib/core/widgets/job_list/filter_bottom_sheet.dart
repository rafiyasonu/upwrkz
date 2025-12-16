import 'package:flutter/material.dart';

import '../../../features/job_list/data/models/job_filter_model.dart';

class FilterBottomSheet extends StatelessWidget {
  final JobFilterResponse filters;

  const FilterBottomSheet({super.key, required this.filters});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Filter jobs",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Category Dropdown
          DropdownButtonFormField(
            hint: const Text("Select Category"),
            items: filters.categories.map((cat) {
              return DropdownMenuItem(
                value: cat.id,
                child: Text(cat.name),
              );
            }).toList(),
            onChanged: (value) {},
          ),



          const SizedBox(height: 12),

          // Experience Level
          DropdownButtonFormField(
            hint: const Text("Experience Level"),
            items: filters.experienceLevels.map((exp) {
              return DropdownMenuItem(
                value: exp.id,
                child: Text(exp.name),
              );
            }).toList(),
            onChanged: (value) {},
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: call job list API with filters
            },
            child: const Text("Apply Filters"),
          ),
        ],
      ),
    );
  }
}