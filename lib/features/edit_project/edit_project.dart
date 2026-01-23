import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

import '../../../../Utils/auth_user.dart';
import '../../../../core/widgets/bottom_sheets/post_project_step_one.dart';
import '../../../../core/widgets/bottom_sheets/post_project_step_two.dart';
import '../../../../core/widgets/bottom_sheets/post_project_step_three.dart';
import '../../../../core/widgets/header/header.dart';
import '../../../../core/widgets/popups/success.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';
import '../sidebar_menu_screens/presentation/pages/notification.dart';

class EditProject extends StatefulWidget {
  final String projectId;

  const EditProject({
    super.key,
    required this.projectId,
  });

  @override
  State<EditProject> createState() => _EditProjectState();
}

class _EditProjectState extends State<EditProject> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final AuthUser _authUser = AuthUser();
  String freelancerTypeLabel = "";
  bool isPosting = false;
  bool isLoading = true;

  /// ---------------- STEP 1 ----------------
  String title = "";
  String description = "";
  String categoryId = "";
  String subCategoryId = "";
  String categoryName = "";
  String subCategoryName = "";
  String? attachmentOriginalName;

  /// ---------------- STEP 2 ----------------
  String projectType = "";
  List<Map<String, String>> skills = [];
  List<String> screeningQuestions = [];
  bool coverLetterRequired = false;

  /// ---------------- STEP 3 ----------------
  String visibility = "";
  String freelancerType = "";
  String freelancerCount = "1";
  String paymentType = "";
  String experienceLevelKey = "";
  String? durationKey;
  String? timeRequiredKey;
  String budget = "";

  Map<String, dynamic> durationMap = {};
  Map<String, dynamic> timeRequiredMap = {};

  @override
  void initState() {
    super.initState();
    _loadProjectDetails();
    _loadOptions();
  }

  /// ================= LOAD PROJECT =================
  Future<void> _loadProjectDetails() async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "/projectdetails/details",
      data: {"project_id": widget.projectId},
      requireAuth: true,
    );

    if (response != null && response["status"] == 1) {
      final projectData = response["response"]["data"]["projectData"];

      final project = projectData["project"];
      final additional = projectData["project_additional"];
      final category = projectData["project_category"];
      final settings = projectData["project_settings"];
      final questions = projectData["project_question"];
      final projectSkills = projectData["project_skills"];
      final files = projectData["project_files"];

      setState(() {
        /// STEP 1
        title = project["project_title"] ?? "";
        description = additional["project_description"] ?? "";

        categoryId = category["category_id"].toString();
        subCategoryId = category["category_subchild_id"].toString();
        categoryName = category["category_name"];
        subCategoryName = category["category_subchild_name"];
        /// STEP 2
        coverLetterRequired =
            additional["project_is_cover_required"] == 1;

        screeningQuestions = questions != null
            ? List<String>.from(
          questions.map((q) => q["question"].toString()),
        )
            : [];

        skills = projectSkills != null
            ? List<Map<String, String>>.from(
          projectSkills.map((s) => {
            "id": s["skill_id"].toString(),
            "name": s["skill_name"].toString(),
          }),
        )
            : [];
        /// STEP 2
        coverLetterRequired =
            additional["project_is_cover_required"] == 1;

        screeningQuestions = questions != null
            ? List<String>.from(
          questions.map((q) => q["question_title"].toString()),
        )
            : [];

        projectType = settings["project_type_code_name"] ?? "";
        /// STEP 3
        final isPublic =
            settings["is_visible_anyone"] == 1 ||
                settings["is_visible_anyone"] == "1";

        final isPrivate =
            settings["is_visible_private"] == 1 ||
                settings["is_visible_private"] == "1";

        final isInvite =
            settings["is_visible_invite"] == 1 ||
                settings["is_visible_invite"] == "1";

        if (isPublic) {
          visibility = "Public";
        } else if (isPrivate) {
          visibility = "private";
        } else if (isInvite) {
          visibility = "invite";
        } else {
          visibility = "invite"; // fallback
        }

        paymentType =
        settings["is_fixed"] == 1 ? "fixed" : "hourly";

        experienceLevelKey =
            settings["experience_level_key"] ?? "";

        budget = settings["budget"]?.toString() ?? "";

        durationKey = settings["hourly_duration"];
        timeRequiredKey = settings["hourly_time_required"];

        // freelancerCount =
        //     project["project_member_required"]?.toString() ?? "1";

        final memberRequired =
            int.tryParse(project["project_member_required"]?.toString() ?? "1") ?? 1;

        freelancerCount = memberRequired.toString();

        freelancerTypeLabel =
        memberRequired == 1
            ? "One freelancer"
            : "More than one freelancer";

        if (files != null && files.isNotEmpty) {
          attachmentOriginalName = files.first["original_name"];
        }
        freelancerType = settings["freelancer_type"] ?? "";
        isLoading = false;
      });
    }
  }

  /// ================= OPTIONS =================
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

  /// ================= BOTTOM SHEETS =================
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
      builder: (_) => EditRequiredDetailsSheet(
        projectType: projectType,
        skills: skills,
        screeningQuestions: screeningQuestions,
        coverLetterRequired: coverLetterRequired,
      ),
    );

    if (result != null) {
      setState(() {
        projectType = result["projectType"];
        skills = List<Map<String, String>>.from(result["skills"]);
        screeningQuestions =
        List<String>.from(result["screeningQuestions"]);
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
        durationKey = result["durationKey"];
        timeRequiredKey = result["timeRequiredKey"];
        budget = result["budget"];
      });
    }
  }

  /// ================= SUBMIT =================
  Future<void> _updateProject() async {
    setState(() => isPosting = true);

    final payload = {
      "project_id": widget.projectId,
      "title": title,
      "description": description,
      "category": categoryId,
      "sub_category": subCategoryId,
      "projectVisibility": visibility,
      "projectPaymentType": paymentType,
      "experience_level": experienceLevelKey,
      "cover_letter_required": coverLetterRequired ? "1" : "0",
      if (paymentType == "fixed") "fixed_budget": budget,
      if (paymentType == "hourly") ...{
        "hourly_duration": durationKey,
        "hourly_duration_time": timeRequiredKey,
      }
    };

    final response = await _authUser.callApi(
      method: "POST",
      api: "/project/postproject",
      data: payload,
      requireAuth: true,
    );

    setState(() => isPosting = false);

    if (response != null && response["status"] == 1) {
      SuccessDialog.show(context, title: "Project Updated");
      Navigator.pop(context);
    }
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const Sidebar(),
      body: Column(
        children: [
          AppHeader(
            onMenuTap: () =>
                _scaffoldKey.currentState!.openDrawer(),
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
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  /// PROJECT DETAILS
                  _sectionCard(
                    title: "Project Details",
                    onEdit: _openEditProjectDetailsSheet,
                    items: [
                      _item("Job title", title),
                      _item("Category", "$categoryName, $subCategoryName"),
                      _item("Description", description),
                      if (attachmentOriginalName != null)
                        _item("Attachment", attachmentOriginalName!),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _sectionCard(
                    title: "Required Details",
                    onEdit: _openEditRequiredDetailsSheet,
                    items: [
                      _item("Project type", projectType),
                      _item(
                        "Skills",
                        skills.isEmpty
                            ? "No skills selected"
                            : skills.map((s) => s["name"]).join(", "),
                      ),
                      _item("Cover letter required", coverLetterRequired ? "Yes" : "No"),
                      _item(
                        "Screening questions",
                        screeningQuestions.isEmpty
                            ? "No questions"
                            : screeningQuestions.join(", "),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  /// VISIBILITY & BUDGET
                  _sectionCard(
                    title: "Visibility & Budget",
                    onEdit: _openEditVisibilityBudgetSheet,
                    items: [
                      _item("Visibility", visibility.toUpperCase()),
                      _item("Freelancer type", freelancerTypeLabel),
                      _item("Freelancers required", freelancerCount),
                      _item("Payment type", paymentType.toUpperCase()),
                      _item("Experience level", experienceLevelKey),

                      if (paymentType == "fixed")
                        _item("Budget", budget),

                      if (paymentType == "hourly") ...[
                        _item(
                          "Project duration",
                          durationMap[durationKey]?["label"] ?? durationKey ?? "-",
                        ),
                        _item(
                          "Time required",
                          timeRequiredMap[timeRequiredKey]?["label"] ?? timeRequiredKey ?? "-",
                        ),
                      ],
                    ],
                  ),

                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const SizedBox(
                height: 55,
                child: Center(
                  child: Text(
                    "Back",
                    style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: isPosting ? null : _updateProject,
              child: Container(
                height: 55,
                color: AppColors.primary,
                alignment: Alignment.center,
                child: const Text(
                  "Finish",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ================= REUSABLE UI =================
  Widget _sectionCard({
    required String title,
    required List<Widget> items,
    VoidCallback? onEdit,
  }) {
    return Container(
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
              Text(title,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
              if (onEdit != null)
                GestureDetector(
                  onTap: onEdit,
                  child: const Icon(
                    Icons.edit,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
            ],
          ),
          const Divider(),
          ...items,
        ],
      ),
    );
  }

  Widget _item(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
              const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }
}
