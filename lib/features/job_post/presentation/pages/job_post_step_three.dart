import 'package:flutter/material.dart';
import 'package:upwrkz/features/job_post/presentation/pages/review_post.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/buttons/back_continue_button.dart';
import '../../../../core/widgets/buttons/job_post_dropdown_field.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class JobPostStepThree extends StatefulWidget {
  const JobPostStepThree({super.key});

  @override
  State<JobPostStepThree> createState() => _JobPostStepThreeState();
}

class _JobPostStepThreeState extends State<JobPostStepThree> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Dropdown values
  String? selectedVisibility;
  String? selectedFreelancer;
  String? selectedPaymenttype;
  String? selectedTimerequired;
  String? selectedExperience;
  String? selectedDuration;

  // Dropdown items
  List<String> visibility = ["Anyone", "Private", "Invite"];
  List<String> freelancer = ["One Freelancer", "More than one freelancer"];
  List<String> paymenttype = ["Hourly", "Fixed"];
  List<String> timerequired = ["More than 30hrs/week", "Less than 30hrs/week", "Not sure"];
  List<String> experiencelevel = ["Entry level", "Intermediate level", "Expert level"];
  List<String> duration = ["Less than 1 month", "1-2 months", "More than 3 months"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeader(
            onMenuTap: () => _scaffoldKey.currentState!.openDrawer(),
            onNotificationTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
            onLanguageTap: () {},
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Step Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            "3",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Padding(
                          padding: EdgeInsets.only(top: 5),
                          child: Text(
                            "/",
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              "4",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Center(
                      child: Text(
                        "Visibility & Budget",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Dropdown Fields
                    JobPostDropdownField(
                      label: "Who can see your project",
                      selectedValue: selectedVisibility,
                      items: visibility,
                      onChanged: (value) {
                        setState(() => selectedVisibility = value);
                      },
                    ),

                    const SizedBox(height: 15),

                    JobPostDropdownField(
                      label: "No. of freelancer needed",
                      selectedValue: selectedFreelancer,
                      items: freelancer,
                      onChanged: (value) {
                        setState(() => selectedFreelancer = value);
                      },
                    ),

                    const SizedBox(height: 15),

                    JobPostDropdownField(
                      label: "Payment type",
                      selectedValue: selectedPaymenttype,
                      items: paymenttype,
                      onChanged: (value) {
                        setState(() => selectedPaymenttype = value);
                      },
                    ),

                    const SizedBox(height: 15),

                    // Row Fields
                    Row(
                      children: [
                        Expanded(
                          child: JobPostDropdownField(
                            label: "Experience",
                            selectedValue: selectedExperience,
                            items: experiencelevel,
                            onChanged: (value) {
                              setState(() => selectedExperience = value);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: JobPostDropdownField(
                            label: "Duration",
                            selectedValue: selectedDuration,
                            items: duration,
                            onChanged: (value) {
                              setState(() => selectedDuration = value);
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    JobPostDropdownField(
                      label: "Time required",
                      selectedValue: selectedTimerequired,
                      items: timerequired,
                      onChanged: (value) {
                        setState(() => selectedTimerequired = value);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: BackContinueButton(
        onBack: () => Navigator.pop(context),
        onContinue: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ReviewPost()));
        },
      ),
    );
  }
}
