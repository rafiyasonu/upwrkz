import '../../../job_list/data/models/job_model.dart';

class AllPostingModel {
  final String id;
  final String title;
  final String postedDate;
  final bool isHourly;
  final bool isFixed;
  final int bids;
  final int hired;
  final int messages;
  final bool isFav;
  final String? budget; // ✅ NEW FIELD

  AllPostingModel({
    required this.id,
    required this.title,
    required this.postedDate,
    required this.isHourly,
    required this.isFixed,
    required this.bids,
    required this.hired,
    required this.messages,
    required this.isFav,
    this.budget, // ✅ NEW
  });

  factory AllPostingModel.fromJson(Map<String, dynamic> json) {
    return AllPostingModel(
      id: json["project_id"].toString(),
      title: json["project_title"] ?? "",
      postedDate: json["project_posted_date"] ?? "",
      isHourly: json["is_hourly"] == "1",
      isFixed: json["is_fixed"] == "1",
      bids: int.tryParse(json["bids"].toString()) ?? 0,
      hired: int.tryParse(json["hired"].toString()) ?? 0,
      messages: int.tryParse(json["message"].toString()) ?? 0,
      isFav: json['is_fav']?.toString() == "1",
      budget: json['budget']?.toString(), // ✅ NEW
    );
  }

  String get type => isHourly ? "Hourly" : "Fixed";
}

extension AllPostingToJobMapper on AllPostingModel {
  JobModel toJobModel() {
    return JobModel(
      id: id,
      title: title,

      // ❗ Not available in AllPosting API
      description: "",

      // Derived
      type: isHourly ? "Hourly" : "Fixed",

      // ❗ Not available
      level: "",

      // ❗ Not available
      budget: "Not specified",

      // ❗ Not available
      projectType: "",

      // ❗ Not available
      location: "",
      countryCode: "",
      // Mapping closest meaning
      proposals: bids,

      // Convert "posted date" → "X days ago"
      postedAgo: _formatPostedAgo(postedDate),

      // API does not provide this
      isPaymentVerified: true,

      // UI-friendly
      price: isHourly ? "Hourly" : "Fixed price",

      // ❗ Skills not provided in AllPosting API
      skills: const [],
      isFav: false,
    );
  }

  /// Local helper (same logic as JobModel)
  String _formatPostedAgo(String? date) {
    if (date == null || date.isEmpty) return '';

    final parsed = DateTime.tryParse(date);
    if (parsed == null) return '';

    final diff = DateTime.now().difference(parsed);

    if (diff.inDays > 0) return "${diff.inDays} days ago";
    if (diff.inHours > 0) return "${diff.inHours} hours ago";
    return "Just now";
  }
}
