import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';

import '../../../../Utils/auth_user.dart';
import 'widgets/edit_project_details_sheet.dart';
import 'widgets/edit_project_required_sheet.dart';
import 'widgets/edit_project_visibility_sheet.dart';
import '../../../../core/widgets/popups/success.dart';
import '../../../../core/widgets/sidebar/sidebar.dart';

class EditProject extends StatefulWidget {
  final String projectId;

  const EditProject({super.key, required this.projectId});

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
  String? attachmentFileName; // BACKEND FILE NAME
  String? attachmentOriginalName; // DISPLAY NAME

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
  String? experienceLevelName;
  String? experienceLevelId; // numeric ID for backend (e.g. "1", "2", "3")
  String? durationKey;
  String? timeRequiredKey;
  String budget = "";

  Map<String, dynamic> durationMap = {};
  Map<String, dynamic> timeRequiredMap = {};
  List<dynamic> experienceLevels = [];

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
            additional["project_is_cover_required"]?.toString() == "1";

        screeningQuestions = questions != null
            ? List<String>.from(
                questions.map((q) => q["question_title"].toString()),
              )
            : [];

        skills = projectSkills != null
            ? List<Map<String, String>>.from(
                projectSkills.map(
                  (s) => {
                    "skill_id": s["skill_id"]?.toString() ?? "",
                    "skill_name": s["skill_name"]?.toString() ?? "",
                  },
                ),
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
          visibility = "public";
        } else if (isPrivate) {
          visibility = "private";
        } else if (isInvite) {
          visibility = "invite";
        } else {
          visibility = "invite";
        }

        paymentType = (settings["is_fixed"]?.toString() == "1")
            ? "fixed"
            : "hourly";

        experienceLevelKey = settings["experience_level_key"] ?? "";
        experienceLevelId = settings["experience_level_id"]?.toString();
        experienceLevelName = settings["experience_level_name"]?.toString();

        budget = settings["budget"]?.toString() ?? "";

        durationKey = settings["hourly_duration"];
        timeRequiredKey = settings["hourly_time_required"];

        final memberRequired =
            int.tryParse(
              project["project_member_required"]?.toString() ?? "1",
            ) ??
            1;

        freelancerCount = memberRequired.toString();

        freelancerTypeLabel = memberRequired == 1
            ? t('one_freelancer', fallback: "One freelancer")
            : t(
                'more_than_one_freelancer',
                fallback: "More than one freelancer",
              );

        if (files != null && files.isNotEmpty) {
          final firstFile = files.first;
          final String original = firstFile["original_name"] ?? "";

          if (original.startsWith('{')) {
            try {
              final decoded = Map<String, dynamic>.from(
                Uri.decodeFull(original).startsWith('{')
                    ? {} // fallback
                    : {},
              ); // actual decoding logic below
              // Actually, the original string might be JSON already
            } catch (e) {}
          }

          // Simple heuristic: if it looks like JSON, we'll handle it in the UI or just store it
          attachmentOriginalName = original;
        }
        freelancerType = (freelancerCount == "1") ? "S" : "M";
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
        durationMap = response["response"]["data"]["all_projectDuration"];
        timeRequiredMap =
            response["response"]["data"]["all_projectDurationTime"];
        experienceLevels =
            response["response"]["data"]["all_projectExperienceLevel"] ?? [];

        // If experienceLevelId wasn't in project settings, look it up by key
        if (experienceLevelId == null && experienceLevelKey.isNotEmpty) {
          try {
            final match = experienceLevels.firstWhere(
              (e) => e["experience_level_key"] == experienceLevelKey,
            );
            experienceLevelId = match["experience_level_id"].toString();
          } catch (_) {}
        }

        _validateKeys(); // ✅ ADD THIS LINE HERE
      });
    }
  }

  /// ================= VALIDATE KEYS =================
  void _validateKeys() {
    if (durationKey != null && !durationMap.containsKey(durationKey)) {
      durationKey = null;
    }

    if (timeRequiredKey != null &&
        !timeRequiredMap.containsKey(timeRequiredKey)) {
      timeRequiredKey = null;
    }
  }

  /// ================= BOTTOM SHEETS =================
  Future<void> _openEditProjectDetailsSheet() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProjectEditDetailsSheet(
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
          heightFactor: 0.9,
          child: ProjectEditRequiredSheet(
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
      builder: (_) => ProjectEditVisibilitySheet(
        visibility: visibility,
        freelancerType: freelancerType,
        freelancerCount: freelancerCount,
        paymentType: paymentType,
        experienceLevelKey: experienceLevelKey,
        experienceLevelName: experienceLevelName,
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
        experienceLevelName = result["experienceLevelName"];
        durationKey = result["durationKey"];
        timeRequiredKey = result["timeRequiredKey"];
        budget = result["budget"];
      });
    }
  }

  /// ================= SUBMIT =================
  Future<void> _updateProject() async {
    setState(() => isPosting = true);

    final Map<String, dynamic> payload = {
      "dataid": widget.projectId, // REQUIRED FOR EDIT
      "title": title,
      "description": description,
      "category": categoryId,
      "sub_category": subCategoryId,
      "projectType": projectType,
      "projectVisibility": visibility,
      "projectPaymentType": paymentType,
      "member_required": freelancerType,
      "experience_level": (experienceLevelId ?? experienceLevelKey).toString(),
      "is_cover_required": coverLetterRequired ? "1" : "0",
      if (paymentType == "fixed") "fixed_budget": budget.toString(),
      if (paymentType == "hourly") ...{
        "hourly_duration": (durationKey ?? "").toString(),
        "hourly_duration_time": (timeRequiredKey ?? "").toString(),
      },
      "projectfile[]": (attachmentOriginalName ?? "").toString(),
    };

    if (skills.isNotEmpty) {
      payload["skills"] = skills.map((e) => e["skill_id"]).join(",");
    }

    if (freelancerType == "M") {
      payload["no_of_freelancer"] = freelancerCount;
    }

    for (int i = 0; i < screeningQuestions.length; i++) {
      payload["question[$i]"] = screeningQuestions[i];
    }

    final response = await _authUser.callApi(
      method: "POST",
      api: "/project/postproject",
      data: payload,
      requireAuth: true,
    );

    setState(() => isPosting = false);

    if (response != null && response["status"] == 1) {
      SuccessDialog.show(
        context,
        title: t('project_updated', fallback: "Project Updated"),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(response?["message"] ?? "Failed to update project"),
        ),
      );
    }
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F4F1),
      drawer: const Sidebar(),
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
                    t('edit_project', fallback: "Edit Project"),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            /// STEP INDICATOR
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 20),
            //   child: Column(
            //     children: [
            //       Row(
            //         mainAxisAlignment: MainAxisAlignment.center,
            //         children: [
            //           /// 01 CIRCLE
            //           Container(
            //             height: 28,
            //             width: 28,
            //             decoration: const BoxDecoration(
            //               color: Color(0xFF4C9C2F),
            //               shape: BoxShape.circle,
            //             ),
            //             child: const Center(
            //               child: Padding(
            //                 padding: EdgeInsets.all(2),
            //                 child: Text(
            //                   "01",
            //                   style: TextStyle(
            //                       color: Colors.white,
            //                       fontWeight: FontWeight.bold,
            //                       fontSize: 12
            //                   ),
            //                 ),
            //               ),
            //             ),
            //           ),
            //
            //           const SizedBox(width: 8),
            //
            //           const Text(
            //             "/",
            //             style: TextStyle(
            //                 fontSize: 28,
            //                 fontWeight: FontWeight.w600,
            //                 color: Color(0xFF4C9C2F)
            //             ),
            //           ),
            //
            //           const SizedBox(width: 8),
            //
            //           /// 04 CIRCLE
            //           Container(
            //             height: 28,
            //             width: 28,
            //             decoration: BoxDecoration(
            //               shape: BoxShape.circle,
            //               border: Border.all(
            //                 color: const Color(0xFF4C9C2F),
            //                 width: 1.5,
            //               ),
            //             ),
            //             child: const Center(
            //               child: Padding(
            //                 padding: EdgeInsets.all(2),
            //                 child: Text(
            //                   "04",
            //                   style: TextStyle(
            //                       fontWeight: FontWeight.w600,
            //                       color: Color(0xFF4C9C2F),
            //                       fontSize: 12
            //                   ),
            //                 ),
            //               ),
            //             ),
            //           ),
            //         ],
            //       ),
            //
            //       const SizedBox(height: 8),
            //
            //       /// PROGRESS BAR
            //       ClipRRect(
            //         borderRadius: BorderRadius.circular(30),
            //         child: SizedBox(
            //           height: 5,
            //           child: Stack(
            //             children: [
            //               /// Background
            //               Container(
            //                 width: double.infinity,
            //                 color: Colors.grey.shade300,
            //               ),
            //
            //               /// Gradient Progress
            //               FractionallySizedBox(
            //                 widthFactor: 1,
            //                 child: Container(
            //                   decoration: const BoxDecoration(
            //                     gradient: LinearGradient(
            //                       colors: [
            //                         Color(0xFF255812),
            //                         Color(0xFF4FBE27),
            //                       ],
            //                     ),
            //                   ),
            //                 ),
            //               ),
            //             ],
            //           ),
            //         ),
            //       )
            //     ],
            //   ),
            // ),
            //
            // const SizedBox(height: 35),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildProjectDetailsCard(),
                      const SizedBox(height: 16),
                      buildRequiredDetailsCard(),
                      const SizedBox(height: 16),
                      buildVisibilityBudgetCard(),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
        child: GestureDetector(
          onTap: isPosting ? null : _updateProject,
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF64BE43),
              borderRadius: BorderRadius.circular(30),
            ),
            alignment: Alignment.center,
            child: isPosting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    t('update', fallback: "Update"),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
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
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.insert_drive_file, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(() {
                      if (attachmentOriginalName == null) return "";
                      if (attachmentOriginalName!.startsWith('{')) {
                        try {
                          final data = jsonDecode(attachmentOriginalName!);
                          return data["original_name"] ??
                              data["file_name"] ??
                              attachmentOriginalName!;
                        } catch (e) {
                          return attachmentOriginalName!;
                        }
                      }
                      return attachmentOriginalName!;
                    }(), style: const TextStyle(fontSize: 13)),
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

          /// COVER LETTER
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
      durationText = durationMap[durationKey]["name"] ?? durationKey!;
    }

    if (timeRequiredKey != null &&
        timeRequiredMap.containsKey(timeRequiredKey)) {
      timeText = timeRequiredMap[timeRequiredKey]["name"] ?? timeRequiredKey!;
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
                child: _infoBox(
                  t('levell', fallback: "Level"),
                  (experienceLevelName != null &&
                          experienceLevelName!.isNotEmpty)
                      ? experienceLevelName![0].toUpperCase() +
                            experienceLevelName!.substring(1)
                      : "",
                ),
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

          /// HOURLY CONDITIONS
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

          /// FIXED BUDGET CONDITION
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
