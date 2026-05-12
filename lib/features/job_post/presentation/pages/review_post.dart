import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/widgets/bottom_sheets/post_project_step_one.dart';
import '../../../../core/widgets/bottom_sheets/post_project_step_three.dart';
import '../../../../core/widgets/bottom_sheets/post_project_step_two.dart';
import '../../../../core/widgets/buttons/full_width_button.dart';
import '../../../../core/widgets/popups/success.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../project_screens_employer/presentation/pages/all_posting.dart';

class ReviewPost extends StatefulWidget {
  final int? projectId;
  // STEP 1
  final String title;
  final String description;

  // 🔑 REQUIRED FOR API
  final String categoryId;
  final String subCategoryId;

  // UI ONLY
  final String categoryName;
  final String subCategoryName;

  // STEP 2
  final String projectType;
  final List<Map<String, String>> skills;
  final List<String> screeningQuestions;
  final bool coverLetterRequired;

  // STEP 3
  final String visibility;
  final String freelancerType;
  final String freelancerCount;
  final String paymentType;
  final String experienceLevelKey;
  final String? durationKey;
  final String? timeRequiredKey;
  final String budget;
  final String? attachmentOriginalName;

  const ReviewPost({
    super.key,
    this.projectId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.subCategoryId,
    required this.categoryName,
    required this.subCategoryName,
    required this.projectType,
    required this.skills,
    required this.screeningQuestions,
    required this.coverLetterRequired,
    required this.visibility,
    required this.freelancerType,
    required this.freelancerCount,
    required this.paymentType,
    required this.experienceLevelKey,
    this.durationKey,
    this.timeRequiredKey,
    required this.budget,
    this.attachmentOriginalName,
  });

  @override
  State<ReviewPost> createState() => _ReviewPostState();
}

class _ReviewPostState extends State<ReviewPost> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final AuthUser _authUser = AuthUser();
  bool isPosting = false;

  late String categoryId;
  late String subCategoryId;

  // Editable state (IMPORTANT)
  late String title;
  late String description;
  late String categoryName;
  late String subCategoryName;
  String? attachmentOriginalName;

  // STEP 2 (editable)
  late String projectType;
  late List<Map<String, String>> skills;
  late List<String> screeningQuestions;
  late bool coverLetterRequired;

  // STEP 3 (editable)
  late String visibility;
  late String freelancerType;
  late String freelancerCount;
  late String paymentType;
  late String experienceLevelKey;
  String? durationKey;
  String? timeRequiredKey;
  late String budget;

  Map<String, dynamic> durationMap = {};
  Map<String, dynamic> timeRequiredMap = {};
  List<dynamic> experienceLevels = [];

  @override
  void initState() {
    super.initState();
    title = widget.title;
    description = widget.description;

    // 🔑 STORE IDS
    categoryId = widget.categoryId;
    subCategoryId = widget.subCategoryId;

    categoryName = widget.categoryName;
    subCategoryName = widget.subCategoryName;

    attachmentOriginalName = widget.attachmentOriginalName;

    // STEP 2
    projectType = widget.projectType;
    skills = List.from(widget.skills);
    screeningQuestions = List.from(widget.screeningQuestions);
    coverLetterRequired = widget.coverLetterRequired;

    // STEP 3 ✅
    visibility = widget.visibility;
    freelancerType = widget.freelancerType;
    freelancerCount = widget.freelancerCount;
    paymentType = widget.paymentType;
    experienceLevelKey = widget.experienceLevelKey;
    durationKey = widget.durationKey;
    timeRequiredKey = widget.timeRequiredKey;
    budget = widget.budget;
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "/project/postproject_option",
      requireAuth: true,
    );

    if (response != null && response["status"] == 1) {
      setState(() {
        durationMap = response["response"]["data"]["all_projectDuration"];
        timeRequiredMap =
            response["response"]["data"]["all_projectDurationTime"];
        experienceLevels =
            response["response"]["data"]["all_projectExperienceLevel"] ?? [];
      });
    }
  }

  Future<void> _openEditProjectDetailsSheet() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.96,
        ),
        child: EditProjectDetailsSheet(
          title: title,
          description: description,
          categoryName: categoryName,
          subCategoryName: subCategoryName,
          attachmentOriginalName: attachmentOriginalName,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        title = result["title"];
        description = result["description"];
        categoryName = result["categoryName"];
        subCategoryName = result["subCategoryName"];
        attachmentOriginalName = result["attachmentOriginalName"];
      });
    }
  }

  Future<void> _openEditRequiredDetailsSheet() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.96,
          ),
          child: EditRequiredDetailsSheet(
            projectType: projectType,
            skills: skills,
            screeningQuestions: screeningQuestions,
            coverLetterRequired: coverLetterRequired,
          ),
        );
      },
    );

    if (result != null) {
      setState(() {
        projectType = result["projectType"];
        skills = List<Map<String, String>>.from(result["skills"]);
        screeningQuestions = List<String>.from(result["screeningQuestions"]);
        coverLetterRequired = result["coverLetterRequired"];
      });
    }
  }

  Future<void> _openEditVisibilityBudgetSheet() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.96,
        ),
        child: EditVisibilityBudgetSheet(
          visibility: visibility,
          freelancerType: freelancerType,
          freelancerCount: freelancerCount,
          paymentType: paymentType,
          experienceLevelKey: experienceLevelKey,
          durationKey: durationKey,
          timeRequiredKey: timeRequiredKey,
          budget: budget,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        visibility = result["visibility"];
        freelancerType = result["freelancerType"];
        freelancerCount = result["freelancerCount"];
        paymentType = result["paymentType"];
        experienceLevelKey = result["experienceLevelKey"];

        // ✅ FIXED
        durationKey = result["durationKey"];
        timeRequiredKey = result["timeRequiredKey"];

        budget = result["budget"];
      });
    }
  }

  Future<void> _createProject() async {
    setState(() => isPosting = true);

    final Map<String, dynamic> payload = {
      "title": title,
      "description": description,
      "category": categoryId,
      "sub_category": subCategoryId,
      "projectType": projectType,
      "projectVisibility": visibility,
      "projectPaymentType": paymentType,
      "member_required": freelancerType,
      "experience_level": experienceLevelKey,
      "is_cover_required": coverLetterRequired ? "1" : "0",
    };

    if (skills.isNotEmpty) {
      payload["skills"] = skills.map((e) => e["skill_id"]).join(",");
    }

    if (freelancerType == "M") {
      payload["no_of_freelancer"] = freelancerCount;
    }

    if (paymentType == "fixed") {
      payload["fixed_budget"] = budget;
    }

    if (paymentType == "hourly") {
      if (durationKey != null) {
        payload["hourly_duration"] = durationKey;
      }

      if (timeRequiredKey != null) {
        payload["hourly_duration_time"] = timeRequiredKey;
      }
    }

    for (int i = 0; i < screeningQuestions.length; i++) {
      payload["question[$i]"] = screeningQuestions[i];
    }

    if (attachmentOriginalName != null) {
      payload["projectfile[]"] = attachmentOriginalName;
    }

    /// PRINT PAYLOAD
    debugPrint("========== POST JOB API ==========");
    debugPrint("📤 Payload Sent:");
    debugPrint(payload.toString());

    final response = await _authUser.callApi(
      method: "POST",
      api: "/project/postproject",
      data: payload,
      requireAuth: true,
    );

    setState(() => isPosting = false);

    /// PRINT RESPONSE
    debugPrint("📥 API RESPONSE:");
    debugPrint(response.toString());

    if (response != null && response["status"] == 1) {
      debugPrint("✅ JOB POST SUCCESS");

      SuccessDialog.show(
        context,
        title: t(
          'job_posted_successfully',
          fallback: "Job Posted Successfully",
        ),
      );

      await Future.delayed(const Duration(seconds: 1));

      Navigator.pushReplacement(context, smoothRoute(const AllPosting()));
    } else {
      debugPrint("❌ JOB POST FAILED");
      debugPrint("Error: ${response?["message"]}");
    }

    debugPrint("==================================");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1),
      drawer: const Sidebar(), // Light green background
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// TOP BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 0),
                  Text(
                    t('review_job', fallback: "Review Job"),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            /// STEP INDICATOR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      /// 01 CIRCLE
                      Container(
                        height: 28,
                        width: 28,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4C9C2F),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Padding(
                            padding: EdgeInsets.all(2),
                            child: Text(
                              "04",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      const Text(
                        "/",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4C9C2F),
                        ),
                      ),

                      const SizedBox(width: 8),

                      /// 04 CIRCLE
                      Container(
                        height: 28,
                        width: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Color(0xFF4C9C2F),
                            width: 1.5,
                          ),
                        ),
                        child: const Center(
                          child: Padding(
                            padding: EdgeInsets.all(2),
                            child: Text(
                              "04",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF4C9C2F),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  /// PROGRESS BAR
                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: SizedBox(
                      height: 5,
                      child: Stack(
                        children: [
                          /// Background
                          Container(
                            width: double.infinity,
                            color: Colors.grey.shade300,
                          ),

                          /// Gradient Progress
                          FractionallySizedBox(
                            widthFactor: 1, // progress value
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF255812),
                                    Color(0xFF4FBE27),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 35),

            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildProjectDetailsCard(),
                      SizedBox(height: 16),

                      buildRequiredDetailsCard(),
                      SizedBox(height: 16),

                      buildVisibilityBudgetCard(),
                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsetsGeometry.fromSTEB(15, 0, 15, 20),
        child: FullWidthButton(
          title: t('post_this_job', fallback: "Post this Job"),
          isLoading: isPosting,
          onTap: isPosting ? null : _createProject,
        ),
      ),
    );
  }

  // Reusable Section Card
  Widget buildSectionCard({
    required String title,
    required List<Widget> items,
    VoidCallback? onEdit, // ✅ ADD THIS
  }) {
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
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),

              // ✅ Show edit icon only if onEdit exists
              if (onEdit != null)
                GestureDetector(
                  onTap: onEdit,
                  child: const Icon(
                    Icons.edit,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.grey.shade200),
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
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 15, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  String _getAttachmentDisplayName(String value) {
    if (value.startsWith('{')) {
      try {
        final data = jsonDecode(value);
        return data["original_name"] ?? value;
      } catch (e) {
        return value;
      }
    }
    return value;
  }

  Widget buildProjectDetailsCard() {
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
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('project_details', fallback: "Project Details"),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              GestureDetector(
                onTap: _openEditProjectDetailsSheet,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF6E5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 2),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 10),

          /// TITLE
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),

          const SizedBox(height: 2),

          /// DESCRIPTION
          Text(
            description,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),

          const SizedBox(height: 12),

          /// CATEGORY + SPECIALITY
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('category', fallback: "Category:"),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(categoryName),
                  ],
                ),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('speciality', fallback: "Speciality:"),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(subCategoryName),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          /// FILE CHIP
          if (attachmentOriginalName != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.insert_drive_file, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    _getAttachmentDisplayName(attachmentOriginalName!),
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget buildRequiredDetailsCard() {
    /// SKILL CHIPS
    List<Widget> skillWidgets = [];

    for (int i = 0; i < skills.length && i < 3; i++) {
      skillWidgets.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F1F1),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            skills[i]["skill_name"] ?? "",
            style: const TextStyle(fontSize: 13),
          ),
        ),
      );
    }

    if (skills.length > 3) {
      skillWidgets.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF6E5),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            "${skills.length - 3}+",
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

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
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('requirements', fallback: "Requirements"),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              GestureDetector(
                onTap: _openEditRequiredDetailsSheet,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF6E5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 2),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 10),

          /// PROJECT TYPE ROW
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6E5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.work_outline,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                projectType,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          /// SCREEN QUESTIONS
          Text(
            t('screen_questions', fallback: "Screen Questions:"),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),

          const SizedBox(height: 6),

          if (screeningQuestions.isEmpty)
            Text(
              t('no_screening_questions', fallback: "No screening questions"),
            )
          else
            Column(
              children: List.generate(screeningQuestions.length, (index) {
                final q = screeningQuestions[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${index + 1}. ",
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          q.isNotEmpty
                              ? q[0].toUpperCase() + q.substring(1)
                              : q,
                          style: const TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),

          const SizedBox(height: 12),

          /// SKILLS
          Wrap(spacing: 8, runSpacing: 8, children: skillWidgets),

          const SizedBox(height: 14),

          /// COVER LETTER (kept from previous data)
          Row(
            children: [
              Text(
                t('cover_letter_required', fallback: "Cover Letter Required:"),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                coverLetterRequired
                    ? t('yes', fallback: "Yes")
                    : t('no', fallback: "No"),
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildVisibilityBudgetCard() {
    String durationText = "";
    String timeText = "";

    if (durationKey != null && durationMap.containsKey(durationKey)) {
      durationText = durationMap[durationKey]["name"];
    }

    if (timeRequiredKey != null &&
        timeRequiredMap.containsKey(timeRequiredKey)) {
      timeText = timeRequiredMap[timeRequiredKey]["name"];
    }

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
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('payment_timeline', fallback: "Payment & Timeline"),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              GestureDetector(
                onTap: _openEditVisibilityBudgetSheet,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF6E5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 2),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 12),

          /// TOP INFO
          Row(
            children: [
              Expanded(
                child: _infoBox(
                  t('visibilityy', fallback: "Visibility"),
                  visibility.isNotEmpty
                      ? visibility[0].toUpperCase() + visibility.substring(1)
                      : visibility,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _infoBox(
                  t('pricee', fallback: "Price"),
                  paymentType == "hourly"
                      ? t('hourly', fallback: "Hourly")
                      : t('fixed', fallback: "Fixed"),
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _infoBox(t('levell', fallback: "Level"), () {
                  // Look up display name from loaded experience levels by ID
                  try {
                    final match = experienceLevels.firstWhere(
                      (e) =>
                          e["experience_level_id"].toString() ==
                          experienceLevelKey,
                      orElse: () => null,
                    );
                    final name =
                        match?["experience_level_name"]?.toString() ??
                        experienceLevelKey;
                    return name.isNotEmpty
                        ? name[0].toUpperCase() + name.substring(1)
                        : name;
                  } catch (_) {
                    return experienceLevelKey.isNotEmpty
                        ? experienceLevelKey[0].toUpperCase() +
                              experienceLevelKey.substring(1)
                        : experienceLevelKey;
                  }
                }()),
              ),
            ],
          ),

          const SizedBox(height: 16),

          /// FREELANCER NEEDED
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              t(
                'freelancers_need',
                fallback:
                    "Freelancers Need: ${freelancerType == "M" ? freelancerCount : "1"}",
              ),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),

          /// -------------------------
          /// HOURLY CONDITIONS
          /// -------------------------
          if (paymentType == "hourly") ...[
            const SizedBox(height: 16),

            Row(
              children: [
                if (timeText.isNotEmpty)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('project_time', fallback: "Project Time:"),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(timeText),
                      ],
                    ),
                  ),

                if (durationText.isNotEmpty)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('duration', fallback: "Duration:"),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(durationText),
                      ],
                    ),
                  ),
              ],
            ),
          ],

          /// -------------------------
          /// FIXED BUDGET CONDITION
          /// -------------------------
          if (paymentType == "fixed") ...[
            const SizedBox(height: 16),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('budget', fallback: "Budget:"),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(budget),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoBox(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
