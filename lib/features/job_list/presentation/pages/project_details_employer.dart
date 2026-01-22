import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/features/job_list/data/models/job_model.dart';
import 'package:upwrkz/features/job_list/presentation/pages/milestone_submit_proposal.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../data/models/application_model.dart';
import '../../data/models/job_details_model.dart';
import '../../services/job_details_service.dart';

class ProjectDetailsEmployer extends StatefulWidget {
  final String projectId;
  const ProjectDetailsEmployer({super.key,  required this.projectId,});

  @override
  State<ProjectDetailsEmployer> createState() => _ProjectDetailsEmployerState();
}

class _ProjectDetailsEmployerState extends State<ProjectDetailsEmployer> {
  int selectedIndex = 0; // default tab
  final navItems = buildNavItems();
  bool hasSubmittedProposal = false;   // <= change this based on API or user action

  bool isLoading = true;
  JobDetailsModel? details;

  final JobDetailsService _service = JobDetailsService();

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final data = await _service.fetchJobDetails(
      projectId: widget.projectId,
    );

    if (data != null) {
      setState(() {
        details = JobDetailsModel.fromJson(data);
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  int applicationTabIndex = 0;

  final applicationTabs = [
    "Proposal",
    "Archive",
    "Shortlisted",
    "Interview",
    "Invite",
    "Hire",
  ];

  String get selectedApplicationStatus {
    switch (applicationTabIndex) {
      case 0:
        return "proposal";
      case 1:
        return "archive";
      case 2:
        return "shortlisted";
      case 3:
        return "interview";
      case 4:
        return "invite";
      case 5:
        return "hire";
      default:
        return "proposal";
    }
  }

  final List<ApplicationModel> allApplications = [
    ApplicationModel(
      name: "Asharam Pakhira New",
      role: "PHP Developer, Android Developer",
      status: "proposal",
      description: "Proposal description text",
    ),
    ApplicationModel(
      name: "John Smith",
      role: "Flutter Developer",
      status: "shortlisted",
      description: "Shortlisted candidate proposal",
    ),
    ApplicationModel(
      name: "David Lee",
      role: "Backend Developer",
      status: "interview",
      description: "Interview stage proposal",
    ),
  ];
  List<ApplicationModel> get filteredApplications {
    return allApplications
        .where((app) => app.status == selectedApplicationStatus)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : details == null
            ? const Center(child: Text("Failed to load job details"))
            : Padding(
          padding: const EdgeInsets.fromLTRB(15, 4, 15, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ---------------- HEADER ----------------
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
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
                        padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 0, 0),
                        child: Icon(
                          Icons.arrow_back_ios,
                          size: 18,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),

                  /// 👇 IMPORTANT
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          details!.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '${details!.subCategory}, ${details!.category}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black45,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // ---------- JOB TITLE ----------
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Center(
                          child: Text(
                            'Posted about ${postedAgo(details!.postedDate)}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

// ---------- TABS ----------
                      Row(
                        children: [
                          _tabItem(
                            title: "Details",
                            index: 0,
                            isSelected: selectedIndex == 0,
                            onTap: () {
                              setState(() => selectedIndex = 0);
                            },
                          ),
                          const SizedBox(width: 10),
                          _tabItem(
                            title: "Applications",
                            index: 1,
                            isSelected: selectedIndex == 1,
                            onTap: () {
                              setState(() => selectedIndex = 1);
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),
                      selectedIndex == 0 ? _detailsTab() : _applicationsTab(),

                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // ----------- BOTTOM BUTTONS -----------

      bottomNavigationBar: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(15, 0, 15, 20),
        child: FullWidthButton(
          title: hasSubmittedProposal ? "Revised Proposal" : "Send Proposal",
          onTap: () {
            if (!hasSubmittedProposal) {
              // means button text = "Send Proposal"
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SendProposal(
                    projectId: details?.projectId,
                    isHourly: details?.isHourly,
                  ),
                ),
              );
            } else {
              // Revised Proposal → Do nothing for now
              print("Revised Proposal clicked");
            }
          },
        ),
      ),
    );
  }

  Widget _detailsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _card(
          title: 'Project Description',
          child: Text(
            details!.description,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ),
        const SizedBox(height: 15),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _statCard(details!.isHourly ? "Hourly" : "Fixed", 'Payment Type', Icons.payments, Color(0xFF64BE43)),
              const SizedBox(width: 10),
              _statCard(details!.experienceLevel, 'Experience Level', Icons.school, Color(0xFF02A9E5)),
              const SizedBox(width: 10),
              _statCard(details!.duration, 'Project Duration', Icons.calendar_today, Color(0xFFFFA91D)),
              const SizedBox(width: 10),
              _statCard(details!.timeRequired, 'Time Required', Icons.schedule, Color(0xFF00DD84)),
              const SizedBox(width: 10),
              _statCard(details!.projectType, 'Project Type', Icons.work_outline, Color(0xFFF25C5E)),
              const SizedBox(width: 10),
              _statCard(details!.freelancers, 'No. of freelancer', Icons.person, Color(
                  0xFF5CE5F2)),
            ],
          ),
        ),
        const SizedBox(height: 15),

        // ---------- SKILLS ----------
        Text(
          "Skills and Experties",
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: details!.skills.map((s) {
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _skillCard(s, AppColors.primary),
              );
            }).toList(),
          ),

        ),

        const SizedBox(height: 15),

        // ---------- ACTIVITIES ----------
        _card(
          title: 'Activity',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatItem(
                title: 'Proposal',
                value: details!.totalProposal.toString(),
                valueColor: Colors.pink,
              ),
              _StatItem(
                title: 'Invite',
                value: details!.totalInvite.toString(),
                valueColor: Colors.blue,
              ),
              _StatItem(
                title: 'Interview',
                value: details!.totalInterview.toString(),
                valueColor: Colors.green,
              ),
              _StatItem(
                title: 'Hires',
                value: details!.totalHires.toString(),
                valueColor: Colors.red,
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),
        _card(
          title: 'Client Information',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoRow(
                icon: Icons.business,
                text: details!.clientName,
              ),
              _InfoRow(
                icon: Icons.location_on,
                text: details!.clientCountry,
              ),
              _InfoRow(
                icon: Icons.verified,
                text: details!.isPaymentVerified
                    ? "Payment method verified"
                    : "Payment not verified",
              ),
              _InfoRow(
                icon: Icons.star,
                text:
                "${details!.clientRating} of ${details!.clientReviews} reviews",
              ),
              _InfoRow(
                icon: Icons.work,
                text:
                "${details!.totalProjects} projects • ${details!.totalHired} hires",
              ),
              _InfoRow(
                icon: Icons.attach_money,
                text: "\$${details!.totalSpent} total spent",
              ),
              _InfoRow(
                icon: Icons.calendar_month,
                text:
                "Member since ${DateFormatter.formatDateTime(details!.memberSince)}",
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _applicationsTab() {
    final apps = filteredApplications;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _applicationSubTabs(),
        const SizedBox(height: 12),

        apps.isEmpty
            ? const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 30),
            child: Text(
              "No applications found",
              style: TextStyle(color: Colors.black54),
            ),
          ),
        )
            : ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: apps.length,
          itemBuilder: (context, index) {
            return _applicationCard(
              status: apps[index].status,
              application: apps[index],
            );
          },
        ),
      ],
    );
  }


  Widget _applicationSubTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(applicationTabs.length, (index) {
          final isSelected = applicationTabIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() => applicationTabIndex = index);
            },
            child: Container(
              margin: const EdgeInsets.only(right: 18),
              padding: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                applicationTabs[index],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                  isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected
                      ? AppColors.primary
                      : Colors.black54,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }


  Widget _applicationCard({  required String status,
    required ApplicationModel application,}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- HEADER ----------
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundImage:
                NetworkImage("https://via.placeholder.com/150"),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      application.role,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              _applicationMenu(),
            ],
          ),

          const SizedBox(height: 10),

          // ---------- STATS ----------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _MiniInfo(title: "Location", value: "Hong Kong"),
              _MiniInfo(title: "Rate", value: "\$15/hr"),
              _MiniInfo(title: "Earned", value: "\$1,449"),
              _MiniInfo(title: "Job Success", value: "50%"),
            ],
          ),

          const Divider(height: 20),

          // ---------- DESCRIPTION ----------
          const Text(
            "Proposal Description",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            application.description, // API: proposal description
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _tabItem({
    required String title,
    required int index,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey.shade300,
            ),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.black54,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _applicationMenu() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      onSelected: (value) {
        switch (value) {
          case 'proposal':
            print("View Proposal");
            break;
          case 'shortlist':
            print("Shortlist");
            break;
          case 'interview':
            print("Interview");
            break;
          case 'archive':
            print("Archive");
            break;
          case 'hire':
            print("Hire");
            break;
          case 'message':
            print("Messages");
            break;
        }
      },
      itemBuilder: (context) => [
        _menuItem("proposal", Icons.description, "Proposal"),
        _menuItem("shortlist", Icons.star_border, "Shortlist"),
        _menuItem("interview", Icons.call, "Interview"),
        _menuItem("archive", Icons.archive, "Archive"),
        _menuItem("hire", Icons.check_circle, "Hire"),
        _menuItem("message", Icons.message, "Messages"),
      ],
    );
  }

  PopupMenuItem<String> _menuItem(
      String value,
      IconData icon,
      String text,
      ) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(fontSize: 13)),
        ],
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

Widget _statCard(String title, String info, IconData icon, Color color) {
  return Container(
    width: 148, // optional: keeps slider consistent
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 6),
        Text(
          info,
          style: const TextStyle(fontSize: 12, color: Colors.black87,),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.black87,  fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
Widget _skillCard(String title, Color color) {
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
        Text(
          title,
          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

Widget _card({required String title, required Widget child}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

// ---------- Activity Row ----------
class _StatItem extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;

  const _StatItem({
    required this.title,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

String postedAgo(String dateTime) {
  final posted = DateTime.tryParse(dateTime);
  if (posted == null) return "";

  final diff = DateTime.now().difference(posted);

  if (diff.inDays > 0) {
    return "${diff.inDays} days ago";
  } else if (diff.inHours > 0) {
    return "${diff.inHours} hours ago";
  } else if (diff.inMinutes > 0) {
    return "${diff.inMinutes} minutes ago";
  } else {
    return "Just now";
  }
}

class _MiniInfo extends StatelessWidget {
  final String title;
  final String value;

  const _MiniInfo({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 11, color: Colors.black45),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}