import 'package:flutter/material.dart';

import '../../../Utils/auth_user.dart';
import '../../constants/colors.dart';
import '../buttons/full_width_button.dart';
import '../textfields/onboarding_dropdown_field.dart';
import '../textfields/onboarding_textfield.dart';

class EditVisibilityBudgetSheet extends StatefulWidget {
  final String visibility;
  final String freelancerType;
  final String freelancerCount;
  final String paymentType;
  final String experienceLevelKey;
  final String? durationKey;
  final String? timeRequiredKey;
  final String budget;

  const EditVisibilityBudgetSheet({
    super.key,
    required this.visibility,
    required this.freelancerType,
    required this.freelancerCount,
    required this.paymentType,
    required this.experienceLevelKey,
    this.durationKey,
    this.timeRequiredKey,
    required this.budget,
  });

  @override
  State<EditVisibilityBudgetSheet> createState() =>
      _EditVisibilityBudgetSheetState();
}

class _EditVisibilityBudgetSheetState
    extends State<EditVisibilityBudgetSheet> {
  final AuthUser _authUser = AuthUser();

  final TextEditingController freelancerController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();

  String? selectedVisibility;
  String? selectedFreelancer;
  String? selectedPaymentType;

  String? selectedExperienceKey;
  String? selectedDurationKey;
  String? selectedTimeRequiredKey;

  List<dynamic> experienceLevels = [];
  Map<String, dynamic> durationMap = {};
  Map<String, dynamic> timeRequiredMap = {};

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    selectedVisibility = widget.visibility;
    selectedFreelancer = widget.freelancerType;
    selectedPaymentType = widget.paymentType;
    selectedExperienceKey = widget.experienceLevelKey;
    selectedDurationKey = widget.durationKey;
    selectedTimeRequiredKey = widget.timeRequiredKey;

    freelancerController.text = widget.freelancerCount;
    budgetController.text = widget.budget;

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
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.only(bottom: 20,),
        decoration: const BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            /// HEADER (same as other bottom sheets)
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
            SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: Column(
                children: [

                  /// VISIBILITY
                  OnboardingDropdownField(
                    value: selectedVisibility,
                    hintText: "Who can see your project",
                    items: const ["public", "private", "invite"],
                    onChanged: (v) => setState(() => selectedVisibility = v),
                  ),

                  const SizedBox(height: 15),

                  /// FREELANCER TYPE
                  OnboardingDropdownField(
                    value: selectedFreelancer,
                    hintText: "No. of freelancer required",
                    items: const ["S", "M"],
                    onChanged: (v) => setState(() => selectedFreelancer = v),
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
                    value: selectedPaymentType,
                    hintText: "Payment type",
                    items: const ["hourly", "fixed"],
                    onChanged: (v) => setState(() => selectedPaymentType = v),
                  ),

                  /// EXPERIENCE
                  if (!isLoading && experienceLevels.isNotEmpty && selectedPaymentType != null) ...[
                    const SizedBox(height: 15),
                    OnboardingDropdownField(
                      value: selectedExperienceKey != null &&
                          experienceLevels.any(
                                (e) =>
                            e["experience_level_key"] ==
                                selectedExperienceKey,
                          )
                          ? experienceLevels
                          .firstWhere(
                            (e) =>
                        e["experience_level_key"] ==
                            selectedExperienceKey,
                      )["experience_level_name"]
                          : null,
                      hintText: "Experience",
                      items: experienceLevels
                          .map<String>(
                              (e) => e["experience_level_name"].toString())
                          .toList(),
                      onChanged: (v) {
                        final item = experienceLevels
                            .firstWhere((e) => e["experience_level_name"] == v);
                        setState(() {
                          selectedExperienceKey =
                          item["experience_level_key"];
                        });
                      },
                    ),
                  ],

                  /// HOURLY FLOW
                  if (selectedPaymentType == "hourly") ...[
                    const SizedBox(height: 15),
                    OnboardingDropdownField(
                      value: selectedDurationKey != null &&
                          durationMap.containsKey(selectedDurationKey)
                          ? durationMap[selectedDurationKey]["name"]
                          : null,
                      hintText: "Duration",
                      items: durationMap.values
                          .map<String>((e) => e["name"].toString())
                          .toList(),
                      onChanged: (v) {
                        final key = durationMap.keys
                            .firstWhere((k) => durationMap[k]["name"] == v);
                        setState(() => selectedDurationKey = key);
                      },
                    ),

                    const SizedBox(height: 15),

                    OnboardingDropdownField(
                      value: selectedTimeRequiredKey != null &&
                          timeRequiredMap.containsKey(selectedTimeRequiredKey)
                          ? timeRequiredMap[selectedTimeRequiredKey]["name"]
                          : null,
                      hintText: "Time required",
                      items: timeRequiredMap.values
                          .map<String>(
                              (e) => e["name"].toString())
                          .toList(),
                      onChanged: (v) {
                        final key = timeRequiredMap.keys.firstWhere(
                              (k) =>
                          timeRequiredMap[k]["name"] == v,
                        );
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

                  const SizedBox(height: 24),

                  /// SAVE BUTTON
                  FullWidthButton(
                    title: "Save Changes",
                    onTap: () {
                      Navigator.pop(context, {
                        "visibility": selectedVisibility,
                        "freelancerType": selectedFreelancer,
                        "freelancerCount": freelancerController.text,
                        "paymentType": selectedPaymentType,
                        "experienceLevelKey": selectedExperienceKey,
                        "durationKey": selectedDurationKey,
                        "timeRequiredKey": selectedTimeRequiredKey,
                        "budget": budgetController.text,
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
