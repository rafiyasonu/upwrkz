import 'package:flutter/material.dart';
import '../../../features/job_list/data/models/job_filter_model.dart';

class FilterBottomSheet extends StatefulWidget {
  final JobFilterResponse filters;

  const FilterBottomSheet({super.key, required this.filters});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  String? selectedCategoryId;
  String? selectedSubCategoryId;
  String? selectedJobType;
  String? selectedPaymentType;
  String? selectedExperience;

  final minBudgetCtrl = TextEditingController();
  final maxBudgetCtrl = TextEditingController();

  List<SubCategory> get subCategories {
    final category = widget.filters.categories
        .where((c) => c.id == selectedCategoryId)
        .toList();
    return category.isEmpty ? [] : category.first.subCategories;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Filter jobs",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            /// Category
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Category"),
              value: selectedCategoryId,
              items: widget.filters.categories.map((cat) {
                return DropdownMenuItem(
                  value: cat.id,
                  child: Text(cat.name),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  selectedCategoryId = val;
                  selectedSubCategoryId = null;
                });
              },
            ),

            const SizedBox(height: 12),

            /// Speciality (Sub Category)
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Speciality"),
              value: selectedSubCategoryId,
              items: subCategories.map((sub) {
                return DropdownMenuItem(
                  value: sub.id,
                  child: Text(sub.name),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => selectedSubCategoryId = val);
              },
            ),

            const SizedBox(height: 12),

            /// Experience Level
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Experience Level"),
              value: selectedExperience,
              items: widget.filters.experienceLevels.map((exp) {
                return DropdownMenuItem(
                  value: exp.id,
                  child: Text(exp.name),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => selectedExperience = val);
              },
            ),

            const SizedBox(height: 12),

            /// Payment Type (Hourly / Fixed)
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Payment Type"),
              value: selectedPaymentType,
              items: widget.filters.hourlyTypes.map((p) {
                return DropdownMenuItem(
                  value: p.value,
                  child: Text(p.name),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => selectedPaymentType = val);
              },
            ),

            const SizedBox(height: 12),

            /// Job Type
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Job Type"),
              value: selectedJobType,
              items: widget.filters.jobTypes.map((job) {
                return DropdownMenuItem(
                  value: job.value,
                  child: Text(job.name),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => selectedJobType = val);
              },
            ),

            const SizedBox(height: 16),

            /// Budget
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: minBudgetCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                    const InputDecoration(labelText: "Min Budget"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: maxBudgetCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                    const InputDecoration(labelText: "Max Budget"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            /// Apply
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, {
                    "category": selectedCategoryId,
                    "speciality": selectedSubCategoryId,
                    "experience": selectedExperience,
                    "payment_type": selectedPaymentType,
                    "job_type": selectedJobType,
                    "min_budget": minBudgetCtrl.text,
                    "max_budget": maxBudgetCtrl.text,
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
