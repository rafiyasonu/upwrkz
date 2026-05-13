import 'package:flutter/material.dart';

import '../../../Utils/auth_user.dart';
import '../../../core/widgets/buttons/full_width_button.dart';
import '../../../core/widgets/textfields/onboarding_dropdown_field.dart';
import '../../../core/widgets/textfields/onboarding_textfield.dart';

class ProjectEditVisibilitySheet extends StatefulWidget {
  final String visibility;
  final String freelancerType;
  final String freelancerCount;
  final String paymentType;
  final String experienceLevelKey;
  final String? experienceLevelName;
  final String? durationKey;
  final String? timeRequiredKey;
  final String budget;

  const ProjectEditVisibilitySheet({
    super.key,
    required this.visibility,
    required this.freelancerType,
    required this.freelancerCount,
    required this.paymentType,
    required this.experienceLevelKey,
    this.experienceLevelName,
    this.durationKey,
    this.timeRequiredKey,
    required this.budget,
  });

  @override
  State<ProjectEditVisibilitySheet> createState() =>
      _ProjectEditVisibilitySheetState();
}

class _ProjectEditVisibilitySheetState
    extends State<ProjectEditVisibilitySheet> {
  final AuthUser _authUser = AuthUser();

  final TextEditingController freelancerController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();

  String? selectedVisibility;
  String? selectedFreelancer;
  String? selectedPaymentType;

  String? selectedExperienceKey;
  String? selectedDurationKey;
  String? selectedTimeRequiredKey;
  String? selectedExperienceName;
  String? selectedExperienceId; // numeric ID for backend

  List<dynamic> experienceLevels = [];
  Map<String, dynamic> durationMap = {};
  Map<String, dynamic> timeRequiredMap = {};

  bool isLoading = false;

  Map<String, String> freelancerMap = {
    "One freelancer": "S",
    "More than one freelancer": "M",
  };

  Map<String, String> visibilityMap = {
    "Public": "public",
    "Private": "private",
    "Invite": "invite",
  };

  /// 🔐 SAFETY FUNCTION (prevents dropdown crash)
  String? safeValue(String? value, List<String> items) {
    return items.contains(value) ? value : null;
  }

  @override
  void initState() {
    super.initState();

    selectedVisibility = widget.visibility;
    selectedFreelancer = widget.freelancerType;
    selectedPaymentType = widget.paymentType;
    selectedExperienceKey = widget.experienceLevelKey;
    selectedExperienceName = widget.experienceLevelName;
    selectedDurationKey = widget.durationKey;
    selectedTimeRequiredKey = widget.timeRequiredKey;

    freelancerController.text = widget.freelancerCount;
    budgetController.text = widget.budget;

    // Initialize with dummy data so it shows instantly while loading API options
    if (widget.experienceLevelKey.isNotEmpty && widget.experienceLevelName != null) {
      experienceLevels = [
        {
          "experience_level_key": widget.experienceLevelKey,
          "experience_level_name": widget.experienceLevelName,
        }
      ];
    }

    _loadOptions();
  }

  Future<void> _loadOptions() async {
    setState(() => isLoading = true);

    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/postproject_option",
      requireAuth: true,
    );

    setState(() => isLoading = false);

    if (response != null && response["status"] == 1) {
      final data = response["response"]["data"];
      setState(() {
        experienceLevels = data["all_projectExperienceLevel"];
        durationMap = data["all_projectDuration"];
        timeRequiredMap = data["all_projectDurationTime"];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final experienceNames = experienceLevels
        .map<String>((e) => e["experience_level_name"].toString())
        .toList();


    if (selectedExperienceKey != null) {
      try {
        selectedExperienceName = experienceLevels
            .firstWhere(
              (e) => e["experience_level_key"] == selectedExperienceKey,
        )["experience_level_name"];
      } catch (_) {
        selectedExperienceName = null;
      }
    }


    final durationNames = durationMap.values
        .map<String>((e) => e["name"].toString())
        .toList();

    final timeNames = timeRequiredMap.values
        .map<String>((e) => e["name"].toString())
        .toList();

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 10,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF6F4F1),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            color: Colors.white,
            child: const Center(
              child: Text(
                "Edit Visibility & Budget",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
          ),

          const SizedBox(height: 10),

          /// BODY
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  /// VISIBILITY
                  OnboardingDropdownField(
                    value: visibilityMap.entries
                        .firstWhere((e) => e.value == selectedVisibility,
                            orElse: () => visibilityMap.entries.first)
                        .key,
                    hintText: "Who can see your project",
                    items: visibilityMap.keys.toList(),
                    onChanged: (v) => setState(() => selectedVisibility = visibilityMap[v]),
                  ),
        
                  const SizedBox(height: 15),
        
                  /// FREELANCER TYPE
                  OnboardingDropdownField(
                    value: selectedFreelancer != null
                        ? freelancerMap.entries
                        .firstWhere((e) => e.value == selectedFreelancer)
                        .key
                        : null,
                    hintText: "No. of freelancer required",
                    items: freelancerMap.keys.toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedFreelancer = freelancerMap[value];
        
                        /// clear count when switching back to single freelancer
                        if (selectedFreelancer != "M") {
                          freelancerController.clear();
                        }
                      });
                    },
                  ),
        
                  if (selectedFreelancer == "M") ...[
                    const SizedBox(height: 15),
                    OnboardingTextField(
                      controller: freelancerController,
                      label: "Enter no. of freelancer",
                    ),
                  ],
        
                  const SizedBox(height: 15),
        
                  /// PAYMENT TYPE
                  OnboardingDropdownField(
                    value: selectedPaymentType != null
                        ? selectedPaymentType![0].toUpperCase() +
                            selectedPaymentType!.substring(1)
                        : null,
                    hintText: "Payment type",
                    items: const ["Hourly", "Fixed"],
                    onChanged: (v) =>
                        setState(() => selectedPaymentType = v?.toLowerCase()),
                  ),
        
                  /// EXPERIENCE
                  if (!isLoading && experienceLevels.isNotEmpty) ...[
                    const SizedBox(height: 15),
                    OnboardingDropdownField(
                      value: safeValue(
                        selectedExperienceName,
                        experienceNames,
                      ),
                      hintText: "Experience",
                      items: experienceNames,
                      onChanged: (v) {
                        final item = experienceLevels.firstWhere(
                                (e) =>
                            e["experience_level_name"].toString() == v);
                        setState(() {
                          selectedExperienceKey =
                              item["experience_level_key"];
                          selectedExperienceName =
                              item["experience_level_name"];
                          selectedExperienceId =
                              item["experience_level_id"].toString();
                        });
                      },
                    ),
                  ],
        
                  /// HOURLY FLOW
                  if (selectedPaymentType == "hourly") ...[
                    const SizedBox(height: 15),
                    OnboardingDropdownField(
                      value: safeValue(
                        durationMap[selectedDurationKey]?["name"],
                        durationNames,
                      ),
                      hintText: "Duration",
                      items: durationNames,
                      onChanged: (v) {
                        final key = durationMap.keys.firstWhere(
                                (k) => durationMap[k]["name"] == v);
                        setState(() => selectedDurationKey = key);
                      },
                    ),
        
                    const SizedBox(height: 15),
        
                    OnboardingDropdownField(
                      value: safeValue(
                        timeRequiredMap[selectedTimeRequiredKey]?["name"],
                        timeNames,
                      ),
                      hintText: "Time required",
                      items: timeNames,
                      onChanged: (v) {
                        final key = timeRequiredMap.keys.firstWhere(
                                (k) => timeRequiredMap[k]["name"] == v);
                        setState(() => selectedTimeRequiredKey = key);
                      },
                    ),
                  ],
        
                  /// FIXED FLOW
                  if (selectedPaymentType == "fixed") ...[
                    const SizedBox(height: 15),
                    OnboardingTextField(
                      controller: budgetController,
                      label: "Enter your fixed budget",
                    ),
                  ],
        
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FullWidthButton(
              title: "Save Changes",
              onTap: () {
                Navigator.pop(context, {
                  "visibility": selectedVisibility,
                  "freelancerType": selectedFreelancer,
                  "freelancerCount": freelancerController.text,
                  "paymentType": selectedPaymentType,
                  "experienceLevelKey": selectedExperienceId ?? selectedExperienceKey,
                  "experienceLevelName": selectedExperienceName,
                  "durationKey": selectedDurationKey,
                  "timeRequiredKey": selectedTimeRequiredKey,
                  "budget": budgetController.text,
                });
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
