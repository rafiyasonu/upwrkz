import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../Utils/auth_user.dart';
import '../../../features/freelancer_list/presentation/pages/hire_freelancer.dart';
import '../../../features/project_screens_employer/data/models/all_posting_model.dart';
import '../buttons/two_action_button.dart';
import '../textfields/onboarding_dropdown_field.dart';

class HireFreelancerDialog extends StatefulWidget {
  final String memberId;

  const HireFreelancerDialog({super.key, required this.memberId});

  @override
  State<HireFreelancerDialog> createState() => _HireFreelancerDialogState();
}

class _HireFreelancerDialogState extends State<HireFreelancerDialog> {

  AllPostingModel? selectedProject;
  bool isLoading = false;
  List<AllPostingModel> projects = [];

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  /// FETCH PROJECTS FROM API
  Future<void> _fetchProjects() async {
    setState(() => isLoading = true);

    final authUser = AuthUser();

    final response = await authUser.callApi(
      method: "GET",
      api: "/project/myproject",
      extraQuery: {
        "project_status": 2, // backend requirement
      },
    );

    if (response != null && response["status"] == 1) {
      final list = response["response"]?["data"]?["list"] as List<dynamic>?;

      projects = list != null
          ? list.map((e) => AllPostingModel.fromJson(e)).toList()
          : [];
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _header(context),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Project',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 10),
                _projectDropdown(),
                const SizedBox(height: 20),
                TwoActionButtons(
                  leftText: "Cancel",
                  rightText: "Process",
                  onLeftTap: () => Navigator.pop(context),
                  onRightTap: () async {
                    if (selectedProject == null) return;

                    // Close the dialog first
                    Navigator.pop(context);
                    print('seleceted freelnacer :${ widget.memberId}');
                    // Navigate to Offer Screen
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HireFreelancer(
                          projectId: selectedProject!.id,
                          projectTitle: selectedProject!.title,
                          bidId: widget.memberId, // ✅ FIX
                          memberId: widget.memberId,
                        ),
                      ),
                    );

                    // Optional: handle returned result from OfferScreen
                    if (result != null) {
                      debugPrint("Offer submitted for project id: $result");
                    }
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ENHANCED HEADER
  Widget _header(BuildContext context) {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(15, 10, 15, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Hire Freelancer',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ), // For balance
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(
                Icons.close,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ENHANCED DROPDOWN - USING OnboardingDropdownField
  Widget _projectDropdown() {
    if (isLoading) {
      return _loadingBox();
    }

    if (projects.isEmpty) {
      return _emptyBox();
    }

    return DropdownButtonFormField<String>(
      value: selectedProject?.id, // ✅ use unique ID
      decoration: InputDecoration(
        hintText: 'Choose a project',
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: projects.map((project) {
        return DropdownMenuItem<String>(
          value: project.id, // ✅ unique value
          child: Text(project.title ?? ''),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedProject = projects.firstWhere(
                (e) => e.id == value,
          );
        });
      },
    );
  }

  Widget _loadingBox() {
    return Container(
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
  Widget _emptyBox() {
    return Container(
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const Text(
        "No projects available",
        style: TextStyle(color: Colors.grey),
      ),
    );
  }

  /// ACTION BUTTONS
  Widget _actionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: selectedProject == null ? null : () {
              // Handle hire action
              Navigator.pop(context, selectedProject);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
              disabledBackgroundColor: Colors.grey.shade300,
            ),
            child: const Text(
              'Hire Now',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

}