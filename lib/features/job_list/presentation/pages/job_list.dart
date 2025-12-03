import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/cards/job_card.dart';
import '../../data/models/job_model.dart';

class JobList extends StatefulWidget {
  const JobList({Key? key}) : super(key: key);

  @override
  State<JobList> createState() => _JobListState();
}

class _JobListState extends State<JobList>
    with SingleTickerProviderStateMixin {

  int selectedIndex = 0; // default tab
  final navItems = buildNavItems();

  final List<JobModel> jobs = [
    JobModel(
      title: "Social Media Marketing",
      type: "Fixed",
      level: "Intermediate (\$\$)",
      budget: "\$10.00",
      description:
      "I need a digital marketing specialist for my business social media marketing. I need an expert who can help  me to grow my business and popular it among all the generation.",
      skills: ["Content Creation", "Strategic Planning", "Analytics & Optimization"],
      isPaymentVerified: true,
      proposals: "0",
      location: "India",
      projectType: "One time project",
      price: "\$10.00",
      postedAgo: "3 days ago",
    ),
    JobModel(
      title: "Website Development",
      type: "Fixed",
      level: "Intermediate (\$\$)",
      budget: "\$10.00",
      description:
      "I need a digital marketing specialist for my business social media marketing.",
      skills: ["Content Creation", "Strategic Planning", "Analytics & Optimization"],
      isPaymentVerified: true,
      proposals: "0",
      location: "India",
      projectType: "One time project",
      price: "\$10.00",
      postedAgo: "3 days ago",
    ),
    JobModel(
      title: "App Building",
      type: "Fixed",
      level: "Intermediate (\$\$)",
      budget: "\$10.00",
      description:
      "I need a digital marketing specialist for my business social media marketing.",
      skills: ["Content Creation", "Strategic Planning", "Analytics & Optimization"],
      isPaymentVerified: true,
      proposals: "0",
      location: "India",
      projectType: "One time project",
      price: "\$10.00",
      postedAgo: "3 days ago",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
          child: Column(
            children: [

              // ---------------- HEADER ----------------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    "assets/images/logo.png",
                    height: 40,
                  ),
                  GestureDetector(
                    child: const Icon(
                      Icons.notifications,
                      size: 28,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),

              // ---------------- SEARCH BAR ----------------
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        height: 50,
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.black54),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: "Search jobs",
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Filter Icon
                    const Icon(
                      Icons.sort,
                      color: AppColors.primary,
                      size: 30,
                    ),
                  ],
                ),
              ),

              // ---------------- JOB LIST ----------------
              Expanded(
                child: ListView(
                  children: jobs.map((job) => JobCard(job: job)).toList(),
                ),
              ),
            ],
          ),
        ),
      ),

      // ---------------- BOTTOM NAVIGATION ----------------
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: selectedIndex,
        items: navItems,
        onItemSelected: (index) {
          setState(() => selectedIndex = index);
        },
      ),
    );
  }
}
