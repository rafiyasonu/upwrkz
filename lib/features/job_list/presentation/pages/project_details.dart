import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/job_list/data/models/job_model.dart';
import 'package:upwrkz/features/job_list/presentation/pages/milestone_submit_proposal.dart';

import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../test.dart';

class JobDetails extends StatefulWidget {
  final JobModel job;

  const JobDetails({super.key, required this.job});

  @override
  State<JobDetails> createState() => _JobDetailsState();
}

class _JobDetailsState extends State<JobDetails> {
  int selectedIndex = 0; // default tab
  final navItems = buildNavItems();
  bool hasSubmittedProposal = false;   // <= change this based on API or user action

  @override

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 2, 15, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ---------------- HEADER ----------------
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context); // ← Go back
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          6,
                          0,
                          0,
                          0,
                        ),
                        child: Icon(
                          Icons.arrow_back_ios,
                          size: 18, // optional: reduce size so it fits nicely
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    "Project ",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    "details",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // ---------- JOB TITLE ----------
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.job.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        "Data Warehousing Expert, Data Science & Analytics",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black54
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _statCard('Payment verified', Icons.check_circle, Color(0xFF64BE43)),
                            const SizedBox(width: 10),
                            _statCard('2 Freelancers needed', Icons.people, Color(0xFF02A9E5)),
                            const SizedBox(width: 10),
                            _statCard('Posted 3 days ago', Icons.access_time_filled, Color(0xFFFFA91D)),
                            const SizedBox(width: 10),
                            _statCard('One time project', Icons.sticky_note_2, Color(0xFF00DD84)),
                            const SizedBox(width: 10),
                            _statCard('Located in India', Icons.share_location, Color(0xFFF25C5E)),
                          ],
                        ),
                      ),
                      // ---------- SUMMARY ----------
                      Padding(
                        padding: const EdgeInsetsGeometry.fromSTEB(0, 15, 0, 15),
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Summary",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                widget.job.description,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // ---------- PROJECT INFO ----------
                      Padding(
                        padding: const EdgeInsetsGeometry.fromSTEB(0, 0, 0, 15),
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Project Info",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 15),

                              Row(
                                children: [
                                  const Icon(Icons.access_time, color: Colors.black54),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Less than 30hrs",
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        Text(
                                          "Hours/Week",
                                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  const Icon(Icons.calendar_month_outlined, color: Colors.black54),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "1-3 Months",
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        Text(
                                          "Duration",
                                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  const Icon(Icons.work_outline, color: Colors.black54),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Intermediate",
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        Text(
                                          "Experience Level",
                                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  const Icon(Icons.account_balance_wallet_outlined, color: Colors.black54),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "\$15.00 - \$30.00",
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        Text(
                                          "Hourly",
                                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // ---------- SKILLS ----------
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          "Skills and Experties",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _skillCard('Content Creation', Color(0xFFF25C5E)),
                            const SizedBox(width: 10),
                            _skillCard('Strategic Planning', Color(0xFF02A9E5)),
                            const SizedBox(width: 10),
                            _skillCard('Analysys Optimization', Color(0xFFFFA91D)),
                            const SizedBox(width: 10),
                            _skillCard('Community Management', Color(0xFF00DD84)),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      // ---------- ACTIVITIES ----------
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Activity on this job",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),

                            _activityRow("Proposals:", "5"),
                            _activityRow("Invites:", "2"),
                            _activityRow("Interviews:", "3"),
                            _activityRow("Hires:", "4"),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // ----------- BOTTOM BUTTONS -----------
      bottomNavigationBar: Container(
        height: 65,
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                color: Colors.black12, blurRadius: 6, offset: Offset(0, -2)),
          ],
        ),
        child: Row(
          children: [
            // SAVE JOB BUTTON
            Expanded(
              child: GestureDetector(
                onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProjectDetailsScreen(),
                      ),
                    );
                },
                child: Container(
                  alignment: Alignment.center,
                  child: const Text(
                    "Save Job",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ),
              ),
            ),

            // SEND / REVISED PROPOSAL BUTTON
            Expanded(
              child: GestureDetector(
                onTap: () {
                  if (!hasSubmittedProposal) {
                    // means button text = "Send Proposal"
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SendProposal(),
                      ),
                    );
                  } else {
                    // Revised Proposal → Do nothing for now
                    print("Revised Proposal clicked");
                  }
                },
                child: Container(
                  alignment: Alignment.center,
                  color: Colors.green,
                  child: Text(
                    hasSubmittedProposal ? "Revised Proposal" : "Send Proposal",
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }

  // ---------- SKILL CHIP ----------
  Widget _skillChip(String text, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}

Widget _statCard(String title, IconData icon, Color color) {
  return Container(
    width: 110, // optional: keeps slider consistent
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.black87),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
Widget _skillCard(String title, Color color) {
  return Container(
    width: 114, // optional: keeps slider consistent
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}


// ---------- Activity Row ----------
class _activityRow extends StatelessWidget {
  final String title;
  final String value;

  const _activityRow(this.title, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 15)),
          Text(value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
