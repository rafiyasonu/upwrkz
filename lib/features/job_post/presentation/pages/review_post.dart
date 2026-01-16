import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/bottom_sheets/post_project_step_one.dart';
import '../../../../core/widgets/bottom_sheets/post_project_step_three.dart';
import '../../../../core/widgets/bottom_sheets/post_project_step_two.dart';
import '../../../../core/widgets/buttons/back_continue_button.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/popups/success.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../../../dashboard/presentation/pages/employer_dashboard.dart';
import '../../../project_screens_employer/presentation/pages/all_posting.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';

class ReviewPost extends StatefulWidget {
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
        durationMap =
        response["response"]["data"]["all_projectDuration"];
        timeRequiredMap =
        response["response"]["data"]["all_projectDurationTime"];
      });
    }
  }

  Future<void> _openEditProjectDetailsSheet() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditProjectDetailsSheet(
        title: title,
        description: description,
        categoryName: categoryName,
        subCategoryName: subCategoryName,
        attachmentOriginalName: attachmentOriginalName,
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
        return FractionallySizedBox(
          heightFactor: 0.9, // 👈 leaves space at the top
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
      builder: (_) => EditVisibilityBudgetSheet(
        visibility: visibility,
        freelancerType: freelancerType,
        freelancerCount: freelancerCount,
        paymentType: paymentType,
        experienceLevelKey: experienceLevelKey,
        durationKey: durationKey,
        timeRequiredKey: timeRequiredKey,
        budget: budget,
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

      // REQUIRED IDS
      "category": categoryId,
      "sub_category": subCategoryId,

      "projectType": projectType,
      "projectVisibility": visibility,
      "projectPaymentType": paymentType,

      // freelancer
      "member_required": freelancerType,
      "experience_level": experienceLevelKey,
      "cover_letter_required": coverLetterRequired ? "1" : "0",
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
    if (screeningQuestions.isNotEmpty) {
      payload["questions[]"] = screeningQuestions;
    }
    if (attachmentOriginalName != null) {
      payload["projectfile[]"] = attachmentOriginalName;
    }

    debugPrint("📦 CLEAN PAYLOAD = $payload");
    final response = await _authUser.callApi(
      method: "POST",
      api: "/project/postproject",
      data: payload,
      requireAuth: true,
    );

    setState(() => isPosting = false);

    if (response != null && response["status"] == 1) {
      SuccessDialog.show(context, title: "Job Posted Successfully");
      await Future.delayed(const Duration(seconds: 1));
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AllPosting()),
      );
    }
  }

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
                              fontSize: 13,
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
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
                                fontSize: 13,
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
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ---------- Project Details ---------- //
                    buildSectionCard(
                      title: "Project Details",
                      onEdit: _openEditProjectDetailsSheet,
                      items: [
                        buildItem("Job title", title),
                        buildItem("Category", "$categoryName, $subCategoryName"),
                        buildItem("Description", description),
                        buildItem(
                          "Attachment",
                          attachmentOriginalName ?? "No file uploaded",
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ---------- Required Details ---------- //
                    buildSectionCard(
                      title: "Required Details",
                      onEdit: _openEditRequiredDetailsSheet,
                      items: [
                        buildItem("Project type", projectType),
                        buildItem(
                          "Screen questions",
                          screeningQuestions.isEmpty
                              ? "No screening questions"
                              : screeningQuestions.join(", "),
                        ),
                        buildItem(
                          "Required skills",
                          skills.map((e) => e["skill_name"]).join(", "),
                        ),
                        buildItem(
                          "Required cover letter",
                          coverLetterRequired ? "Yes" : "No",
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ---------- Visibility & Budget ---------- //
                    buildSectionCard(
                      title: "Visibility & Budget",
                      onEdit: _openEditVisibilityBudgetSheet,
                      items: [
                        buildItem("Project visibility", visibility),
                        buildItem(
                          "Freelancer needed",
                          freelancerType == "M" ? freelancerCount : "1",
                        ),
                        buildItem("Price", paymentType),
                        buildItem("Experience level", experienceLevelKey),

                        if (paymentType == "hourly") ...[
                          buildItem(
                            "Project duration",
                            durationKey != null && durationMap.containsKey(durationKey)
                                ? durationMap[durationKey]["name"]
                                : "",
                          ),
                          buildItem(
                            "Project time",
                            timeRequiredKey != null && timeRequiredMap.containsKey(timeRequiredKey)
                                ? timeRequiredMap[timeRequiredKey]["name"]
                                : "",
                          ),
                        ],

                        if (paymentType == "fixed")
                          buildItem("Budget", budget),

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
                onTap: isPosting ? null : _createProject,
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
          ],
        )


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
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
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
