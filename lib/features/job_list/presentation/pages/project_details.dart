import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/features/job_list/data/models/job_model.dart';
import 'package:upwrkz/features/job_list/presentation/pages/milestone_submit_proposal.dart';

import '../../../../Utils/date_formatter.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/bottom_navigation/nav_item.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import '../../data/models/job_details_model.dart';
import '../../services/job_details_service.dart';
import '../../../../Utils/auth_user.dart';

class JobDetails extends StatefulWidget {
  final JobModel job;

  const JobDetails({super.key, required this.job});

  @override
  State<JobDetails> createState() => _JobDetailsState();
}

class _JobDetailsState extends State<JobDetails> {
  int selectedIndex = 0; // default tab
  final navItems = buildNavItems();
  bool hasSubmittedProposal =
      false; // <= change this based on API or user action

  bool isLoading = true;
  JobDetailsModel? details;

  final JobDetailsService _service = JobDetailsService();
  final AuthUser _authUser = AuthUser();
  bool isVerified = false;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() {
      isLoading = true;
    });
    await Future.wait([_loadDetails(), _checkVerification()]);
    setState(() {
      isLoading = false;
    });
  }

  Future<void> _loadDetails() async {
    try {
      final res = await _service.fetchJobDetails(projectId: widget.job.id);

      if (res != null) {
        details = JobDetailsModel.fromJson(res);
      }
    } catch (e) {
      debugPrint("JobDetails error: $e");
    }
  }

  Future<void> _checkVerification() async {
    try {
      final res = await _authUser.callApi(
        method: "GET",
        api: "/user/profile_verification",
        requireAuth: true,
      );

      if (res != null && res["status"] == 1) {
        final data = res["response"]?["data"];
        if (data != null) {
          final isDocVerified = data["is_doc_verified"];
          isVerified = isDocVerified?.toString() == "1";
        }
      }
    } catch (e) {
      debugPrint("Verification check error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark, // For iOS
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.primary,

      body: Column(
        children: [
          // ---------------- HEADER ----------------
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              bottom: 16,
            ),
            decoration: const BoxDecoration(color: AppColors.primary),
            child: Row(
              children: [
                /// Back
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),

                const SizedBox(width: 15),

                /// Title
                Expanded(
                  child: Text(
                    t('job_details', fallback: "Job Details"),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                /// Notification icon
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      smoothRoute(const NotificationScreen()),
                    );
                  },
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_none,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      Positioned(
                        right: 2,
                        top: 0,
                        child: Container(
                          height: 8,
                          width: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF73CA1D),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---------------- BODY CONTENT ----------------
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF6F4F1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : details == null
                    ? Center(
                        child: Text(
                          t(
                            'failed_to_load_job_details',
                            fallback: "Failed to load job details",
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ---------- JOB TITLE & MAIN INFO ----------
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _verificationBanner(
                                        details!.isPaymentVerified,
                                      ),
                                      Text(
                                        t(
                                          'posted_about',
                                          fallback:
                                              'Posted ${postedAgo(details!.postedDate)}',
                                        ),
                                        style: const TextStyle(
                                          color: Color(0xFF1976D2),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 15),
                                  Text(
                                    details!.title,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    "${details!.category}, ${details!.subCategory}",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 15),

                            // ---------- PROJECT DESCRIPTION ----------
                            _cardWidget(
                              title: t(
                                'project_description',
                                fallback: 'Project Description',
                              ),
                              child: Text(
                                details!.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  height: 1.6,
                                ),
                              ),
                            ),

                            const SizedBox(height: 15),

                            // ---------- PROJECT INFO GRID ----------
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t('project_info', fallback: "Project info"),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      final itemWidth =
                                          (constraints.maxWidth - 12) / 2;
                                      return Wrap(
                                        spacing: 10,
                                        runSpacing: 10,
                                        children: [
                                          if (details!.projectType.isNotEmpty)
                                            SizedBox(
                                              width: itemWidth,
                                              child: _infoTile(
                                                title: t(
                                                  'project_typee',
                                                  fallback: "Project Type",
                                                ),
                                                value: details!.projectType,
                                                icon: Icons.work_outline,
                                                iconColor: const Color(
                                                  0xFF1976D2,
                                                ),
                                                iconBgColor: const Color(
                                                  0xFFE3F2FD,
                                                ),
                                              ),
                                            ),
                                          SizedBox(
                                            width: itemWidth,
                                            child: _infoTile(
                                              title: t(
                                                'duration',
                                                fallback: "Duration",
                                              ),
                                              value: details!.duration,
                                              icon:
                                                  Icons.calendar_today_outlined,
                                              iconColor: const Color(
                                                0xFF7B1FA2,
                                              ),
                                              iconBgColor: const Color(
                                                0xFFF3E5F5,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: itemWidth,
                                            child: _infoTile(
                                              title: t(
                                                'freelancers',
                                                fallback: "Freelancers",
                                              ),
                                              value: details!.freelancers
                                                  .toString(),
                                              icon: Icons.people_outline,
                                              iconColor: const Color(
                                                0xFF7B1FA2,
                                              ),
                                              iconBgColor: const Color(
                                                0xFFF3E5F5,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: itemWidth,
                                            child: _infoTile(
                                              title: t(
                                                'proposals',
                                                fallback: "Proposals",
                                              ),
                                              value: details!.totalProposal
                                                  .toString(),
                                              icon: Icons
                                                  .insert_drive_file_outlined,
                                              iconColor: const Color(
                                                0xFF64BE43,
                                              ),
                                              iconBgColor: const Color(
                                                0xFFD7EECE,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: itemWidth,
                                            child: _infoTile(
                                              title: t(
                                                'payment_type',
                                                fallback: "Payment Type",
                                              ),
                                              value: details!.isHourly
                                                  ? t(
                                                      'hourly',
                                                      fallback: "Hourly",
                                                    )
                                                  : t(
                                                      'fixed',
                                                      fallback: "Fixed",
                                                    ),
                                              icon: Icons.payment_outlined,
                                              iconColor: const Color(
                                                0xFF1976D2,
                                              ),
                                              iconBgColor: const Color(
                                                0xFFE3F2FD,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: itemWidth,
                                            child: _infoTile(
                                              title: t(
                                                'experiencee',
                                                fallback: "Experience",
                                              ),
                                              value: details!.experienceLevel,
                                              icon: Icons.trending_up,
                                              iconColor: const Color(
                                                0xFFFFA91D,
                                              ),
                                              iconBgColor: const Color(
                                                0xFFFDE6BF,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: itemWidth,
                                            child: _infoTile(
                                              title: t(
                                                'rate',
                                                fallback: "Rate",
                                              ),
                                              value: details!.projectBudget,
                                              icon: Icons.attach_money_outlined,
                                              iconColor: const Color(
                                                0xFF64BE43,
                                              ),
                                              iconBgColor: const Color(
                                                0xFFD7EECE,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 15),

                            // ---------- SKILLS ----------
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFFFF3E0),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.star_outline_rounded,
                                          size: 14,
                                          color: Color(0xFFE65100),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        t(
                                          'skills_and_expertise',
                                          fallback: "Skills and Expertise",
                                        ),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  buildSkills(details!.skills),
                                ],
                              ),
                            ),

                            const SizedBox(height: 15),

                            // ---------- ACTIVITIES ON JOB ----------
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFE8F5E9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.analytics_outlined,
                                          size: 14,
                                          color: Color(0xFF2E7D32),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        t(
                                          'activities_on_job',
                                          fallback: "Activities on this job",
                                        ),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _statCard(
                                          details!.totalInvite.toString(),
                                          t('invite', fallback: "Invite"),
                                          const Color(0xFF64BE43),
                                          bgColor: const Color(0xFFF1FBEB),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _statCard(
                                          details!.totalInterview.toString(),
                                          t(
                                            'interviews',
                                            fallback: "Interviews",
                                          ),
                                          const Color(0xFF02A9E5),
                                          bgColor: const Color(0xFFE3F2FD),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _statCard(
                                          details!.totalHires.toString(),
                                          t('hires', fallback: "Hires"),
                                          const Color(0xFFFFA91D),
                                          bgColor: const Color(0xFFFFF3E0),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 15),

                            // ---------- CLIENT INFO ----------
                            clientInfoCard(details!),

                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),

      // ----------- BOTTOM BUTTONS -----------
      bottomNavigationBar: (isLoading || details == null)
          ? const SizedBox() // ❌ Hide during loading
          : (details?.alreadyBid?.isHired == true)
          ? const SizedBox() // ❌ Hide if hired
          : Container(
              color: const Color(0xFFF6F4F1),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isVerified) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Text(
                        t(
                          'verify_docs_to_send_proposal',
                          fallback:
                              'Verify your documents to send the proposal',
                        ),
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  FullWidthButton(
                    title: hasSubmittedProposal
                        ? t('revised_proposal', fallback: "Revised Proposal")
                        : t('send_proposals', fallback: "Send Proposals"),
                    color: isVerified
                        ? const Color(0xFF64BE43)
                        : Colors.grey.shade400,
                    onTap: isVerified
                        ? () {
                            if (!hasSubmittedProposal) {
                              Navigator.push(
                                context,
                                smoothRoute(
                                  SendProposal(
                                    projectId: details?.projectId,
                                    isHourly: details?.isHourly,
                                  ),
                                ),
                              );
                            } else {
                              print("Revised Proposal clicked");
                            }
                          }
                        : null,
                  ),
                ],
              ),
            ),
    );
  }

  // ---------- HELPER WIDGETS & METHODS ----------

  Widget _verificationBanner(bool isVerified) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: isVerified ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isVerified ? const Color(0xFFC8E6C9) : const Color(0xFFFFCDD2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isVerified ? Icons.verified : Icons.gpp_maybe,
            color: isVerified ? Colors.green : Colors.red,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            isVerified
                ? t('verified', fallback: "Payment Verified")
                : t('notverified', fallback: "Payment not verified"),
            style: TextStyle(
              color: isVerified ? Colors.green[800] : Colors.red[800],
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSkills(List<String> skills) {
    final visibleSkills = skills.take(5).toList();
    final remaining = skills.length - visibleSkills.length;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...visibleSkills.map((skill) => _skillChip(skill)),
        if (remaining > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFE0B2)),
            ),
            child: Text(
              "+$remaining",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Color(0xFFE65100),
              ),
            ),
          ),
      ],
    );
  }

  Widget _skillChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }
}

Widget _statCard(String title, String info, Color color, {Color? bgColor}) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
    decoration: BoxDecoration(
      color: bgColor ?? Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8),
      ],
      border: Border(bottom: BorderSide(color: color, width: 2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          info,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

Widget _statChipWidget(
  String title, {
  IconData? icon,
  Color? bgColor,
  Color? textColor,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
    decoration: BoxDecoration(
      color: bgColor ?? const Color(0xFFF3FEF0),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: (bgColor ?? const Color(0xFFF3FEF0)).withOpacity(0.8),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: textColor ?? AppColors.primary),
          const SizedBox(width: 6),
        ],
        Text(
          title,
          maxLines: 1,
          style: TextStyle(
            fontSize: 12,
            color: textColor ?? AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

Widget _cardWidget({required String title, required Widget child}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

Widget clientInfoCard(JobDetailsModel details) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// HEADER
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              t('client_information', fallback: "Client Information"),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                t(
                  'joined',
                  fallback:
                      "Joined ${DateFormatter.formatDateTime(details.memberSince)}",
                ),
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
        const Divider(height: 1, color: Color(0xFFEEEEEE)),
        const SizedBox(height: 12),

        /// CLIENT NAME & COUNTRY
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.business_center_outlined,
                size: 18,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('company_client', fallback: "Client"),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    details.clientName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                const Text("🇮🇳", style: TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  details.clientCountry,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),

        /// RATING
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.star, color: Colors.amber.shade700, size: 18),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('rating', fallback: "Rating"),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${details.clientRating} (${details.clientReviews} ${t('reviews', fallback: "Reviews")})",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),

        /// PROJECTS + HIRES + SPENT
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _statChipWidget(
                "${details.totalProjects} ${t('projects', fallback: "Projects")}",
                icon: Icons.work_outline,
                bgColor: const Color(0xFFD7EECE),
                textColor: const Color(0xFF2E6B18),
              ),
              const SizedBox(width: 8),
              _statChipWidget(
                "${details.totalHired} ${t('hires', fallback: "Hires")}",
                icon: Icons.people_outline,
                bgColor: const Color(0xFFE3F2FD),
                textColor: const Color(0xFF1565C0),
              ),
              const SizedBox(width: 8),
              _statChipWidget(
                "\$${details.totalSpent} ${t('spentt', fallback: "Spent")}",
                icon: Icons.wallet,
                bgColor: const Color(0xFFF3E5F5),
                textColor: const Color(0xFF6A1B9A),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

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
          Expanded(
            child: Text(text, style: TextStyle(fontWeight: FontWeight.w600)),
          ),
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
    return t('days_ago', fallback: "${diff.inDays} days ago");
  } else if (diff.inHours > 0) {
    return t('hours_ago', fallback: "${diff.inHours} hours ago");
  } else if (diff.inMinutes > 0) {
    return t('minutes_ago', fallback: "${diff.inMinutes} minutes ago");
  } else {
    return t('just_now', fallback: "Just now");
  }
}
