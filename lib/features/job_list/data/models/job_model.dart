import '../../../project_screens_freelancer/data/models/proposal_model.dart';

class JobModel {
  final String id;
  final String title;
  final String description;
  final String type;
  final String level;
  final String budget;
  final String projectType;
  final String location;
  final String countryCode;
  final int proposals;
  final String postedAgo;
  final bool isPaymentVerified;
  final String price;
  final List<String> skills;
  final bool isFav;

  JobModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.level,
    required this.budget,
    required this.projectType,
    required this.location,
    required this.countryCode,
    required this.proposals,
    required this.postedAgo,
    required this.isPaymentVerified,
    required this.price,
    required this.skills,
    required this.isFav,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    final isHourly = json['is_hourly']?.toString() == "1";
    final isFixed = json['is_fixed']?.toString() == "1";

    return JobModel(
      id: json['project_id'] ?? '',
      title: json['project_title'] ?? '',
      description: json['project_short_info'] ?? '',
      type: isHourly
          ? "Hourly"
          : isFixed
          ? "Fixed"
          : "Not sure",
      level: json['experience_level_name'] ?? '',
      budget: json['budget'] != null ? "\$${json['budget']}" : "Not specified",
      projectType: (json['project_type_name'] == null ||
          json['project_type_name'].toString().isEmpty)
          ? 'Not sure'
          : json['project_type_name'],
      location: json['clientInfo']?['client_address']?['country'] ?? '',
      countryCode: json['clientInfo']?['client_address']?['country_code_short'] ?? '',
      proposals: json['total_proposal'] ?? 0,

      // ✅ Derived / UI-friendly fields
      postedAgo: _formatPostedAgo(json['project_posted_date']),
      isPaymentVerified: true, // API does not provide this → default true
      price: isHourly ? "Hourly" : "Fixed price",

      skills: (json['skills'] as List?)
          ?.map((e) => e['skill_name'].toString())
          .toList() ??
          [],
      isFav: json['is_fav']?.toString() == "1",
    );
  }

  // ---------------- Helper ----------------
  static String _formatPostedAgo(String? date) {
    if (date == null) return '';

    final postedDate = DateTime.tryParse(date);
    if (postedDate == null) return '';

    final diff = DateTime.now().difference(postedDate);

    if (diff.inDays > 0) return "${diff.inDays} days ago";
    if (diff.inHours > 0) return "${diff.inHours} hours ago";
    return "Just now";
  }
  factory JobModel.fromProposal(ProposalModel p) {
    return JobModel(
      id: p.projectId,
      title: p.title,
      description: "",
      type: p.isHourly ? "Hourly" : "Fixed",
      level: "",
      budget: "",
      projectType: "",
      location: "",
      proposals: 0,
      countryCode: '',
      postedAgo: "",
      isPaymentVerified: true,
      price: "",
      skills: const [],
      isFav: false,
    );
  }

}
