class JobDetailsModel {
  final String title;
  final String description;
  final String category;
  final String subCategory;
  final String postedDate;

  final bool isHourly;
  final String experienceLevel;
  final String duration;
  final String timeRequired;
  final String projectType;
  final String freelancers;

  final List<String> skills;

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

  JobDetailsModel({
    required this.title,
    required this.description,
    required this.category,
    required this.subCategory,
    required this.postedDate,
    required this.isHourly,
    required this.experienceLevel,
    required this.duration,
    required this.timeRequired,
    required this.projectType,
    required this.freelancers,
    required this.skills,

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
  });

  factory JobDetailsModel.fromJson(Map<String, dynamic> json) {
    final project = json["projectData"]["project"];
    final additional = json["projectData"]["project_additional"];
    final category = json["projectData"]["project_category"];
    final settings = json["projectData"]["project_settings"];
    final proposal = json["projectData"]["proposal"];
    final client = json["projectData"]["clientInfo"];

    return JobDetailsModel(
      title: project["project_title"] ?? "",
      description: additional["project_description"] ?? "",
      category: category["category_name"] ?? "",
      subCategory: category["category_subchild_name"] ?? "",
      postedDate: project["project_posted_date"] ?? "",

      isHourly: settings["is_hourly"] == "1",
      experienceLevel: settings["experience_level_name"] ?? "",
      duration: settings["hourly_duration_name"] ?? "",
      timeRequired: settings["hourly_time_required_name"] ?? "",
      projectType: settings["project_type_code_name"] ?? "",
      freelancers: project["project_member_required"] ?? "0",

      skills: (json["projectData"]["project_skills"] as List)
          .map((e) => e["skill_name"].toString())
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
    );
  }
}