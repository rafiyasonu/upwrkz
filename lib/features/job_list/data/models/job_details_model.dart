class JobDetailsModel {
  // -------- BASIC --------
  final String projectId;
  final String title;
  final String description;
  final String category;
  final String subCategory;
  final String postedDate;
  final String freelancers;

  // -------- SETTINGS --------
  final bool isHourly;
  final String experienceLevel;
  final String duration;
  final String timeRequired;
  final String projectType;
  final String projectBudget;

  // -------- SKILLS --------
  final List<String> skills;

  // -------- QUESTIONS --------
  final List<ProjectQuestion> projectQuestions;

  // -------- FILES --------
  final List<ProjectFile> projectFiles;

  // -------- ACTIVITY --------
  final int totalProposal;
  final int totalInvite;
  final int totalInterview;
  final int totalHires;

  // -------- CLIENT --------
  final String clientName;
  final String clientCountry;
  final bool isPaymentVerified;
  final String clientRating;
  final String clientReviews;
  final int totalProjects;
  final int totalHired;
  final String totalSpent;
  final String memberSince;

  // -------- USER STATE --------
  final bool isOwner;
  final AlreadyBidInfo? alreadyBid;

  JobDetailsModel({
    required this.projectId,
    required this.title,
    required this.description,
    required this.category,
    required this.subCategory,
    required this.postedDate,
    required this.freelancers,

    required this.isHourly,
    required this.experienceLevel,
    required this.duration,
    required this.timeRequired,
    required this.projectType,
    required this.projectBudget,

    required this.skills,
    required this.projectQuestions,
    required this.projectFiles,

    required this.totalProposal,
    required this.totalInvite,
    required this.totalInterview,
    required this.totalHires,

    required this.clientName,
    required this.clientCountry,
    required this.isPaymentVerified,
    required this.clientRating,
    required this.clientReviews,
    required this.totalProjects,
    required this.totalHired,
    required this.totalSpent,
    required this.memberSince,

    required this.isOwner,
    required this.alreadyBid,
  });

  factory JobDetailsModel.fromJson(Map<String, dynamic> json) {
    final projectData = json["projectData"] ?? {};

    final project
    = projectData["project"] ?? {};
    final additional = projectData["project_additional"] ?? {};
    final category = projectData["project_category"] ?? {};
    final settings = projectData["project_settings"] ?? {};
    final proposal = projectData["proposal"] ?? {};
    final client = projectData["clientInfo"] ?? {};


    return JobDetailsModel(
      // -------- BASIC --------
      projectId: project["project_id"] ?? "",
      title: project["project_title"] ?? "",
      description: additional["project_description"] ?? "",
      category: category["category_name"] ?? "",
      subCategory: category["category_subchild_name"] ?? "",
      postedDate: project["project_posted_date"] ?? "",
      freelancers: project["project_member_required"] ?? "0",

      // -------- SETTINGS --------
      isHourly: settings["is_hourly"] == "1",
      experienceLevel: settings["experience_level_name"] ?? "",
      duration: settings["hourly_duration_name"] ?? "",
      timeRequired: settings["hourly_time_required_name"] ?? "",
      projectType: settings["project_type_code_name"] ?? "",
      projectBudget: (settings["budget"] ?? "0").toString(),

      // -------- SKILLS --------
      skills: (projectData["project_skills"] as List? ?? [])
          .map((e) => e["skill_name"].toString())
          .toList(),

      // -------- QUESTIONS --------
      projectQuestions: (projectData["project_question"] as List? ?? [])
          .map((e) => ProjectQuestion.fromJson(e))
          .toList(),

      // -------- FILES --------
      projectFiles: (projectData["project_files"] as List? ?? [])
          .map((e) => ProjectFile.fromJson(e))
          .toList(),

      // -------- ACTIVITY --------
      totalProposal: proposal["total_proposal"] ?? 0,
      totalInvite: proposal["total_invite"] ?? 0,
      totalInterview: proposal["total_interview"] ?? 0,
      totalHires: proposal["total_hires"] ?? 0,

      // -------- CLIENT --------
      clientName: client["client_name"] ?? "",
      clientCountry: client["client_address"]?["country"] ?? "",
      isPaymentVerified: client["client_payment_verify"] == "1",
      clientRating: client["client_review_rating"]?["rating"] ?? "0",
      clientReviews: client["client_review_rating"]?["review"] ?? "0",
      totalProjects: client["client_project_info"]?["total_project"] ?? 0,
      totalHired: client["client_project_info"]?["total_hired"] ?? 0,
      totalSpent: client["client_total_payment"] ?? "0",
      memberSince: client["client_member_since"] ?? "",

      // -------- USER STATE --------
      isOwner: json["is_owner"] ?? false,
      alreadyBid: json["is_already_bid"] != null
          ? AlreadyBidInfo.fromJson(json["is_already_bid"])
          : null,

    );
  }
}

/* =========================
   INLINE SUPPORTING MODELS
   ========================= */

class ProjectQuestion {
  final String id;
  final String title;

  ProjectQuestion({
    required this.id,
    required this.title,
  });

  factory ProjectQuestion.fromJson(Map<String, dynamic> json) {
    return ProjectQuestion(
      id: json["question_id"] ?? "",
      title: json["question_title"] ?? "",
    );
  }
}

class ProjectFile {
  final String id;
  final String name;
  final String url;

  ProjectFile({
    required this.id,
    required this.name,
    required this.url,
  });

  factory ProjectFile.fromJson(Map<String, dynamic> json) {
    return ProjectFile(
      id: json["file_id"] ?? "",
      name: json["original_name"] ?? "",
      url: json["file_url"] ?? "",
    );
  }
}

class AlreadyBidInfo {
  final String bidId;
  final bool isHired;

  AlreadyBidInfo({
    required this.bidId,
    required this.isHired,
  });

  factory AlreadyBidInfo.fromJson(Map<String, dynamic> json) {
    return AlreadyBidInfo(
      bidId: json["bid_id"] ?? "",
      isHired: json["is_hired"] == "1",
    );
  }
}
