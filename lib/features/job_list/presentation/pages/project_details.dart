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
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light, // For iOS
      ),
    );

    return Scaffold(
      backgroundColor: Color(0xFFF6F4F1),

      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.green),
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
            : Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---------------- HEADER ----------------
                    Row(
                      children: [
                        /// Back
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: const Icon(
                            Icons.arrow_back,
                            size: 24,
                            color: Colors.black,
                          ),
                        ),

                        const SizedBox(width: 12),

                        /// Title
                        Text(
                          t('job_details', fallback: "Job Details"),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const Spacer(),

                        /// Notification icon
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              smoothRoute(const NotificationScreen()),
                            );
                          },
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                height: 40,
                                width: 40,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(
                                    0xFF1F5F1A,
                                  ), // dark green background
                                ),
                                child: const Icon(
                                  Icons.notifications_none,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),

                              /// Notification Dot
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  height: 14,
                                  width: 14,
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF7ED321,
                                    ), // light green
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t(
                                          'posted_about',
                                          fallback:
                                              'Posted about ${postedAgo(details!.postedDate)}',
                                        ),
                                        style: const TextStyle(
                                          color: Colors.black54,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        details!.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Container(
                                //   padding: const EdgeInsets.all(6),
                                //   decoration: BoxDecoration(
                                //     shape: BoxShape.circle,
                                //     border: Border.all(color: Color(0xFF4C9C2F)),
                                //   ),
                                //   child: const Icon(
                                //     Icons.favorite_border,
                                //     color: Color(0xFF4C9C2F),
                                //     size: 20,
                                //   ),
                                // )
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${details!.subCategory}, ${details!.category}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  if (details!.projectType.isNotEmpty) ...[
                                    _statChip(details!.projectType),
                                    const SizedBox(width: 6),
                                  ],
                                  _statChip(
                                    "${details!.freelancers} ${t('freelancer', fallback: "Freelancer")}",
                                  ),
                                  const SizedBox(width: 6),
                                  _statChip(
                                    "${details!.totalProposal.toString()} ${t('proposal', fallback: "Proposal")}",
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 15),
                            _InfoRow(
                              icon: Icons.verified,
                              text: details!.isPaymentVerified
                                  ? t(
                                      'payment_method_verified',
                                      fallback: "Payment method verified",
                                    )
                                  : t(
                                      'payment_not_verified',
                                      fallback: "Payment not verified",
                                    ),
                            ),
                            const SizedBox(height: 10),
                            _card(
                              title: t(
                                'project_description',
                                fallback: 'Project Description',
                              ),
                              child: Text(
                                details!.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  /// Title
                                  Text(
                                    t('project_info', fallback: "Project info"),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.black87,
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  /// Grid info
                                  Padding(
                                    padding: const EdgeInsetsGeometry.fromSTEB(
                                      10,
                                      0,
                                      0,
                                      0,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _infoItem(
                                            t(
                                              'payment_type',
                                              fallback: "Payment Type",
                                            ),
                                            details!.isHourly
                                                ? t(
                                                    'hourly',
                                                    fallback: "Hourly",
                                                  )
                                                : t('fixed', fallback: "Fixed"),
                                          ),
                                        ),
                                        Expanded(
                                          child: _infoItem(
                                            t('duration', fallback: "Duration"),
                                            details!.duration,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  Padding(
                                    padding: const EdgeInsetsGeometry.fromSTEB(
                                      10,
                                      0,
                                      0,
                                      0,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _infoItem(
                                            t(
                                              'experience_level',
                                              fallback: "Experience Level",
                                            ),
                                            details!.experienceLevel,
                                          ),
                                        ),
                                        Expanded(
                                          child: _infoItem(
                                            t('rate', fallback: "Rate"),
                                            details!.projectBudget,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                ],
                              ),
                            ),
                            const SizedBox(height: 15),
                            // ---------- SKILLS ----------
                            Text(
                              t(
                                'skills_and_expertise',
                                fallback: "Skills and Experties",
                              ),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            buildSkills(details!.skills),

                            const SizedBox(height: 15),
                            Text(
                              t(
                                'activities_on_job',
                                fallback: "Activities on this job",
                              ),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _statCard(
                                    details!.totalInvite.toString(),
                                    t('invite', fallback: "Invite"),
                                    const Color(0xFF64BE43),
                                  ),
                                ),
                                const SizedBox(width: 10),

                                Expanded(
                                  child: _statCard(
                                    details!.totalInterview.toString(),
                                    t('interviews', fallback: "Interviews"),
                                    const Color(0xFF02A9E5),
                                  ),
                                ),
                                const SizedBox(width: 10),

                                Expanded(
                                  child: _statCard(
                                    details!.totalHires.toString(),
                                    t('hires', fallback: "Hires"),
                                    const Color(0xFFFFA91D),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),

                            clientInfoCard(details!),

                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),

      // ----------- BOTTOM BUTTONS -----------
      bottomNavigationBar: (isLoading || details == null)
          ? const SizedBox() // ❌ Hide during loading
          : (details?.alreadyBid?.isHired == true)
          ? const SizedBox() // ❌ Hide if hired
          : Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 20),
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
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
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

  // ---------- SKILL CHIP ----------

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
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "+$remaining",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }

  Widget _skillChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

Widget _statCard(String title, String info, Color color) {
  return Container(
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
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          info,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

Widget _statChip(String title) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8),
      ],
    ),
    child: Text(
      title,
      maxLines: 1,
      softWrap: false,
      style: const TextStyle(
        fontSize: 12,
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      textAlign: TextAlign.center,
    ),
  );
}

Widget _infoItem(String title, String value) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    ],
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
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w600,
          ),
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
        BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        const SizedBox(height: 10),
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
      borderRadius: BorderRadius.circular(12),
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
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                t(
                  'joined',
                  fallback:
                      "Joined ${DateFormatter.formatDateTime(details.memberSince)}",
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        /// CLIENT NAME
        Row(
          children: [
            const Icon(Icons.description, size: 18, color: Colors.black54),
            const SizedBox(width: 8),
            Text(
              details.clientName,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),

        const SizedBox(height: 12),

        /// RATING + COUNTRY
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(Icons.star, color: Colors.orange, size: 18),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      "${details.clientRating} (${details.clientReviews} ${t('reviews', fallback: "Reviews")})",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                const Text("🇮🇳", style: TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  details.clientCountry,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 12),

        /// PROJECTS + HIRES
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.description_outlined, size: 18),
                const SizedBox(width: 6),
                Text(
                  "${details.totalProjects} ${t('total_project_posted', fallback: "total Project posted")}",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Text(
              "${details.totalHired} ${t('hires', fallback: "hires")}",
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),

        const SizedBox(height: 12),

        /// TOTAL SPENT
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined, size: 18),
                const SizedBox(width: 6),
                Text(
                  t('total_spent', fallback: "Total Spent:"),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Text(
              "\$${details.totalSpent}",
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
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
