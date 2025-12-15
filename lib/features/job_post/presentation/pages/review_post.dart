import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/buttons/back_continue_button.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/popups/success.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../dashboard/presentation/pages/employer_dashboard.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class ReviewPost extends StatefulWidget {
  const ReviewPost({super.key});

@override
State<ReviewPost> createState() => _ReviewPostState();
}

class _ReviewPostState extends State<ReviewPost> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),// Light green background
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
                padding: const EdgeInsetsGeometry.fromSTEB(15, 20, 15, 30),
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
                        "Review Post",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ---------- Project Details ---------- //
                    buildSectionCard(
                      title: "Project Details",
                      items: [
                        buildItem("Job title", "Social Media Marketing"),
                        buildItem(
                          "Category",
                          "Digital Marketing, Social Media Marketing",
                        ),
                        buildItem(
                          "Description",
                          "I need a digital marketing specialist for my business social media marketing.",
                        ),
                        Container(
                          padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text("dmproject.pdf"),
                        )
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ---------- Required Details ---------- //
                    buildSectionCard(
                      title: "Required Details",
                      items: [
                        buildItem("Project type", "One time project"),
                        buildItem(
                          "Screen questions",
                          "Do you have experience in social media marketing?",
                        ),
                        buildItem(
                          "Required skills",
                          "Content creation, Strategic planning, Analytics & Optimization.",
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ---------- Visibility & Budget ---------- //
                    buildSectionCard(
                      title: "Visibility & Budget",
                      items: [
                        buildItem("Project visibility", "Everyone"),
                        buildItem("Freelancer needed", "2"),
                        buildItem("Price", "Per hour"),
                        buildItem("Experience level", "Expert"),
                        buildItem("Project duration", "More than one month"),
                        buildItem("Project time", "Less than 30hr / week"),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

        ],
      ),
        bottomNavigationBar: Row(
          children: [
            // BACK BUTTON
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  height: 55,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    "Back",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            // FINISH BUTTON
            Expanded(
              child: GestureDetector(
                onTap: () {
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(builder: (_) => const ReviewPost()),
                  // );
                },
                child: GestureDetector(
                  onTap: () async {
                    // Show success popup
                    SuccessDialog.show(
                      context,
                      title: "Job Posted Successfully",
                    );

                    // Wait 4 seconds
                    await Future.delayed(const Duration(seconds: 1));

                    // Close dialog
                    Navigator.pop(context);

                    // Navigate to employer dashboard
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EmployerDashboard(),
                      ),
                    );
                  },
                  child: Container(
                    height: 55,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(0),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      "Finish",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

              ),
            ),
          ],
        )


    );
  }

  // Reusable Section Card
  Widget buildSectionCard({required String title, required List<Widget> items}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const Icon(Icons.edit, size: 20, color: AppColors.primary,),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          ...items,
        ],
      ),
    );
  }

  // Reusable item block
  Widget buildItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style:
            const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style:
            const TextStyle(fontSize: 15, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
