import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:upwrkz/core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../chatboat/presentation/pages/chat_list_screen.dart';
import '../../../freelancer_list/presentation/pages/hire_freelancer.dart';
import '../../../profile/presentation/pages/profile.dart';

class ApplicationDetailsScreen extends StatefulWidget {
  final bool? isHourly;
  final String? projectId;
  final String bidId;

  // ✅ Add these missing properties
  final String? memberName;
  final String? memberHeading;
  final String? logo;

  const ApplicationDetailsScreen({
    super.key,
    this.isHourly,
    this.projectId,
    required this.bidId,
    this.memberName, // ✅ Added
    this.memberHeading, // ✅ Added
    this.logo, // ✅ Added
  });

  @override
  State<ApplicationDetailsScreen> createState() =>
      _ApplicationDetailsScreenState();
}

class _ApplicationDetailsScreenState extends State<ApplicationDetailsScreen> {
  bool isLoading = true;
  late bool isHourlyProject;

  Map<String, dynamic>? apiData;
  Map<String, dynamic>? freelancer;
  List attachments = [];
  List milestones = [];
  List questions = [];

  String coverLetter = "";

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final AuthUser _authUser = AuthUser();

  List actions = [];
  String memberId = "";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// 🔹 LOAD API DATA
  Future<void> _loadData() async {
    try {
      final response = await AuthUser().callApi(
        method: "GET",
        api: "/projectdetails/biddetails",
        data: {"id": widget.bidId},
      );

      if (response != null && response["status"] == 1) {
        final data = response["response"];

        final memberInfo = data["memberInfo"];
        final proposal = data["proposaldetails"]["proposal"];
        actions = data["proposaldetails"]["button_action"] ?? [];
        print("ACTIONS: $actions");
        memberId = data["memberInfo"]["member_id"].toString();

        freelancer = {
          "name": memberInfo["member_name"],
          "role": memberInfo["member_heading"],
          "rating": memberInfo["avg_rating"],
          "location": memberInfo["country_name"],
          "profileImage": memberInfo["logo"],
        };

        coverLetter = proposal["bid_details"] ?? "";

        attachments = proposal["bid_attachment"] ?? [];
        milestones = proposal["project_bid_milestones"] ?? [];
        questions = data["proposaldetails"]["project_question"] ?? [];

        isHourlyProject =
            data["projects"]?["project_settings"]?["is_hourly"] == "1";

        if (mounted) {
          setState(() {
            apiData = data;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Map<String, String> actionMessages = {
    "archive": t(
      'application_added_to_archive',
      fallback: "Application added to archive",
    ),
    "shortlist": t(
      'application_shortlisted',
      fallback: "Application shortlisted",
    ),
    "shortlist_off": t(
      'application_removed_from_shortlist',
      fallback: "Application removed from shortlist",
    ),
    "interview": t(
      'interview_request_sent',
      fallback: "Interview request sent",
    ),
    "unarchive": t(
      'application_removed_from_archive',
      fallback: "Application removed from archive",
    ),
    "unshortlist": t(
      'application_removed_from_shortlist',
      fallback: "Application removed from shortlist",
    ),
  };

  Future<void> _handleAction({
    required String actionKey,
    required String bidId,
    required String memberId,
  }) async {
    Navigator.pop(context);

    if (actionKey == "hire") {
      final projectId = apiData?["projects"]?["project"]?["project_id"];

      if (projectId == null) {
        debugPrint("❌ projectId is null");
        return;
      }

      // ✅ Use the values from the API response or widget properties
      final memberNameValue = widget.memberName ?? freelancer?["name"] ?? '';
      final memberHeadingValue =
          widget.memberHeading ?? freelancer?["role"] ?? '';
      final logoValue = widget.logo ?? freelancer?["profileImage"] ?? '';

      final result = await Navigator.push(
        context,
        smoothRoute(
          HireFreelancer(
            projectId: projectId.toString(),
            bidId: bidId,
            projectTitle:
                apiData?["projects"]?["project"]?["project_title"]
                    ?.toString() ??
                '',
            memberId: memberId,
            memberName: memberNameValue,
            memberHeading: memberHeadingValue,
            logo: logoValue,
          ),
        ),
      );

      if (result == true && mounted) {
        _loadData(); // ✅ Refresh page data instantly
      }
      return;
    }

    if (actionKey == "messages") {
      Navigator.push(context, smoothRoute(ChatListScreen()));
      return;
    }

    try {
      final projectId = apiData?["projects"]?["project"]?["project_id"];

      final response = await _authUser.callApi(
        method: "POST",
        api: "/projectdetails/update_propasal",
        data: {
          "project_id": projectId,
          "application_id": bidId,
          "formtype": actionKey,
        },
        requireAuth: true,
      );

      /// 🔍 DEBUG LOGS
      debugPrint("------------ ACTION API RESPONSE ------------");
      debugPrint("Action Key  : $actionKey");
      debugPrint("Bid ID      : $bidId");
      debugPrint("Project ID  : $projectId");
      debugPrint("Full Resp   : $response");
      debugPrint("---------------------------------------------");

      /// ✅ Show success message
      if (response != null && response["status"].toString() == "1") {
        debugPrint("✅ ACTION SUCCESS");
        debugPrint("Action Key : $actionKey");
        debugPrint("Bid ID     : $bidId");
        debugPrint("Project ID : $projectId");
        debugPrint("Server Msg : ${response["message"] ?? "No message"}");

        _showSuccess(
          actionMessages[actionKey] ??
              t('action_completed', fallback: "Action completed successfully"),
        );

        _loadData();
      } else {
        debugPrint("❌ ACTION FAILED");
        debugPrint("Response : $response");

        _showSuccess(
          response?["message"] ??
              t('action_completed', fallback: "Action completed"),
        );
      }
    } catch (e) {
      debugPrint("❌ Action Error: $e");
    }
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        if (actions.isEmpty) {
          return const SizedBox(
            height: 120,
            child: Center(
              child: Text(
                "No actions available",
                style: TextStyle(fontSize: 16),
              ),
            ),
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 10),

                ...actions.map((action) {
                  return ListTile(
                    leading: const Icon(Icons.arrow_forward_ios, size: 18),
                    title: Text(
                      action["name"],
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onTap: () => _handleAction(
                      actionKey: action["key"],
                      bidId: widget.bidId,
                      memberId: memberId,
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildAvatar(String? url) {
    if (url == null || url.isEmpty) {
      return const Icon(Icons.person, size: 26, color: Colors.grey);
    }

    if (url.toLowerCase().contains(".svg")) {
      return SvgPicture.network(
        url,
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        placeholderBuilder: (_) =>
            const Icon(Icons.person, size: 26, color: Colors.grey),
      );
    }

    return Image.network(
      url,
      width: 44,
      height: 44,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.person, size: 26, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Column(
        children: [
          /// 🔹 GREEN HEADER
          Container(
            padding: const EdgeInsets.only(
              top: 45,
              left: 16,
              right: 16,
              bottom: 20,
            ),
            decoration: const BoxDecoration(color: AppColors.primary),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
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
                Text(
                  t('application_details', fallback: "Application Details"),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    _openBottomSheet();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.more_vert,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// 🔹 BODY
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF6F4F1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    /// FREELANCER CARD
                    _modernFreelancerCard(freelancer!),

                    const SizedBox(height: 12),

                    /// 🔹 FREELANCER STATS
                    _freelancerStatsCard(),

                    const SizedBox(height: 15),

                    /// COVER LETTER
                    _modernSection(
                      title: t('cover_letter', fallback: "Cover Letter"),
                      child: Text(
                        coverLetter,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ),

                    if (!isHourlyProject) ...[
                      const SizedBox(height: 16),
                      _modernMilestoneCard(),
                    ],

                    const SizedBox(height: 16),
                    _modernQuestions(),

                    if (attachments.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _modernAttachments(),
                    ],

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 FREELANCER CARD
  Widget _modernFreelancerCard(Map<String, dynamic> freelancer) {
    final memberId = apiData?["memberInfo"]?["member_id"]?.toString();
    final profileId = apiData?["memberInfo"]?["profile_id"]?.toString();

    // Only make it tappable if we have valid IDs
    final bool canNavigate =
        memberId != null &&
        memberId.isNotEmpty &&
        profileId != null &&
        profileId.isNotEmpty;

    Widget cardContent = Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.grey.shade200,
            child: ClipOval(child: buildAvatar(freelancer["profileImage"])),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        freelancer["name"] ?? t('unknown', fallback: "Unknown"),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    _infoChip(
                      Icons.star,
                      (freelancer["rating"] ?? 0).toString(),
                      Colors.orange,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  freelancer["role"] ?? t('freelancer', fallback: "Freelancer"),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // Only wrap with InkWell if we can navigate
    if (canNavigate) {
      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            smoothRoute(
              PublicProfile(memberId: memberId, profileId: profileId),
            ),
          );
        },
        child: cardContent,
      );
    }

    return cardContent;
  }

  /// 🔹 FREELANCER STATS CARD (Dynamic)
  Widget _freelancerStatsCard() {
    final proposal = apiData?["proposaldetails"]?["proposal"];
    final member = apiData?["memberInfo"];

    final bidAmount = proposal?["bid_amount"] ?? "0";
    final hourlyRate = member?["member_hourly_rate"] ?? "0";
    final earned = member?["total_earning"] ?? "0";
    final jobs = member?["total_jobs"] ?? "0";
    final hours = member?["total_working_hour"] ?? "0";
    final availabilityRaw = member?["available_per_week"];
    final availability = getAvailabilityText(availabilityRaw);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _statItem(
                  isHourlyProject
                      ? t('hourly_rate', fallback: "Hourly Rate")
                      : t('bid_amount', fallback: "Bid Amount"),
                  isHourlyProject ? "\$$hourlyRate/hr" : "\$$bidAmount",
                ),
              ),
              _divider(),
              Expanded(
                child: _statItem(t('earned', fallback: "Earned"), "\$$earned"),
              ),
              _divider(),
              Expanded(child: _statItem(t('jobs', fallback: "Jobs"), "$jobs")),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (isHourlyProject) ...[
                Expanded(
                  child: _statItem(
                    t('working_hours', fallback: "Working Hours"),
                    "$hours",
                  ),
                ),
                _divider(),
              ],
              if (availabilityRaw != null)
                Expanded(
                  child: _statItem(
                    t('availability', fallback: "Availability"),
                    availability,
                  ),
                ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 34, color: Colors.grey.withOpacity(0.2));
  }

  Widget _statItem(String title, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
      ],
    );
  }

  /// 🔹 MILESTONES
  Widget _modernMilestoneCard() {
    return _modernSection(
      title: t('milestones', fallback: "Milestones (${milestones.length})"),
      child: Column(
        children: List.generate(milestones.length, (index) {
          final milestone = milestones[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade100),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    "${index + 1}",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        milestone["bid_milestone_title"],
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${t('budget', fallback: "Budget")}: \$${milestone["bid_milestone_amount"]}",
                          ),
                          Text(
                            "${t('due', fallback: "Due")}: ${milestone["bid_milestone_due_date"]}",
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  /// 🔹 QUESTIONS
  Widget _modernQuestions() {
    return _modernSection(
      title: t('questions', fallback: "Questions"),
      child: Column(
        children: List.generate(questions.length, (index) {
          final q = questions[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${index + 1}. ${q["question_title"] ?? t('question', fallback: "Question")}",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  q["question_answer"] ??
                      t('no_answer_provided', fallback: "No answer provided"),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  /// 🔹 ATTACHMENTS
  Widget _modernAttachments() {
    if (attachments.isEmpty) return const SizedBox();

    return _modernSection(
      title: t('attachments', fallback: "Attachments"),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: attachments.map<Widget>((att) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              att["name"],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 🔹 CHIP
  Widget _infoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _modernSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  String getAvailabilityText(String? availability) {
    switch (availability) {
      case "fulltime":
        return t('more_than_30_hrs', fallback: "More than 30 hrs/week");
      case "parttime":
        return t('less_than_30_hrs', fallback: "Less than 30 hrs/week");
      case "notsure":
        return t('not_sure', fallback: "Not sure");
      default:
        return t('not_sure', fallback: "Not sure");
    }
  }
}
