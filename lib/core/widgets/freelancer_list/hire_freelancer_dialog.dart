import 'package:dropdown_button2/dropdown_button2.dart';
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

    int page = 1;
    int totalPages = 1;

    List<AllPostingModel> allProjects = [];

    do {
      final response = await authUser.callApi(
        method: "GET",
        api: "/project/myproject",
        extraQuery: {
          "project_status": 2,
          "page": page,
        },
      );

      if (response != null && response["status"] == 1) {
        final data = response["response"]?["data"];

        final list = data?["list"] as List<dynamic>?;

        if (list != null) {
          allProjects.addAll(
            list.map((e) => AllPostingModel.fromJson(e)).toList(),
          );
        }

        totalPages = data?["total_page"] ?? 1;
        page++;
      } else {
        break;
      }
    } while (page <= totalPages);

    projects = allProjects;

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
    if (isLoading) return _loadingBox();
    if (projects.isEmpty) return _emptyBox();

    return DropdownButtonFormField2<String>(
      value: selectedProject?.id,
      isExpanded: true,
      alignment: Alignment.centerLeft,

      hint: const Text(
        'Choose a project',
        style: TextStyle(fontSize: 14, height: 1.2),
      ),

      decoration: InputDecoration(
        contentPadding: const EdgeInsets.fromLTRB(4, 10, 10, 10),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
      ),

      iconStyleData: const IconStyleData(
        icon: Icon(Icons.keyboard_arrow_down),
        iconSize: 22,
        iconEnabledColor: Colors.grey,
      ),

      dropdownStyleData: DropdownStyleData(
        maxHeight: 250,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        offset: const Offset(0, 0),
      ),

      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),

      items: projects.map((project) {
        final isSelected = selectedProject?.id == project.id;

        return DropdownMenuItem<String>(
          value: project.id,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  project.title ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check, size: 18, color: AppColors.primary),
            ],
          ),
        );
      }).toList(),

      onChanged: (value) {
        setState(() {
          selectedProject =
              projects.firstWhere((e) => e.id == value);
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

}