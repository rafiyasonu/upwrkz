class OfferDetailEmployerModel {
  final String contractId;
  final String projectTitle;
  final String contractDetails;
  final double contractAmount;
  final double maxHourLimit;
  final String contractDate;
  final int contractStatus;
  final int allowManualHour;
  final bool isHourly;
  final List<Milestone> milestones;
  final List<Attachment> attachments;
  final String contractorName;
  final String contractorHeading;
  final double contractorAvgRating;
  final String? contractorAvatar; // Added avatar field
  final String? logo; // Added logo field

  OfferDetailEmployerModel({
    required this.contractId,
    required this.projectTitle,
    required this.contractDetails,
    required this.contractAmount,
    required this.maxHourLimit,
    required this.contractDate,
    required this.contractStatus,
    required this.allowManualHour,
    required this.isHourly,
    required this.milestones,
    required this.attachments,
    required this.contractorName,
    required this.contractorHeading,
    required this.contractorAvgRating,
    this.contractorAvatar, // Optional field
    this.logo, // Optional field
  });

  factory OfferDetailEmployerModel.fromJson(Map<String, dynamic> json) {
    final data = json['contractDetails'];
    final contractor = data['contractor'] ?? {};

    return OfferDetailEmployerModel(
      contractId: data['contract_id']?.toString() ?? '',
      projectTitle: data['project_title']?.toString() ?? '',
      contractDetails: data['contract_details']?.toString() ?? '',
      contractAmount:
      double.tryParse(data['contract_amount']?.toString() ?? '0') ?? 0,
      maxHourLimit:
      double.tryParse(data['max_hour_limit']?.toString() ?? '0') ?? 0,
      contractDate: data['contract_date']?.toString() ?? '',
      contractStatus:
      int.tryParse(data['contract_status']?.toString() ?? '0') ?? 0,
      allowManualHour:
      int.tryParse(data['allow_manual_hour']?.toString() ?? '0') ?? 0,
      isHourly: data['is_hourly'] == "1",

      contractorName: contractor['member_name']?.toString() ?? '',
      contractorHeading: contractor['member_heading']?.toString() ?? '',
      contractorAvgRating:
      double.tryParse(contractor['avg_rating']?.toString() ?? '0') ?? 0,
      contractorAvatar: contractor['member_avatar']?.toString(), // Get avatar URL
      logo: json['logo']?.toString(), // Get logo URL

      milestones: (data['milestone'] as List? ?? [])
          .map((e) => Milestone.fromJson(e))
          .toList(),
      attachments: (data['contract_attachment_data'] as List? ?? [])
          .map((e) => Attachment.fromJson(e))
          .toList(),
    );
  }
}

class Milestone {
  final String title;
  final String amount;
  final String dueDate;

  Milestone({
    required this.title,
    required this.amount,
    required this.dueDate,
  });

  factory Milestone.fromJson(Map<String, dynamic> json) {
    return Milestone(
      title: json['milestone_title']?.toString() ?? '',
      amount: json['milestone_amount']?.toString() ?? '',
      dueDate: json['milestone_due_date']?.toString() ?? '',
    );
  }
}

class Attachment {
  final String name;
  final String url;

  Attachment({
    required this.name,
    required this.url,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      name: json['basename']?.toString() ?? '',
      url: json['full_url']?.toString() ?? '',
    );
  }
}