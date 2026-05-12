class OfferDetailsModel {
  final String projectTitle;
  final String contractDetails;
  final String contractAmount;
  final String maxHourLimit;
  final String contractDate;
  final int contractStatus;
  final int allowManualHour;
  final bool isHourly;
  final bool isOwner;
  final List<Milestone> milestones;
  final List<Attachment> attachments;
  final User? owner;
  final User? contractor;
  final String? logo; // Added logo field

  OfferDetailsModel({
    required this.projectTitle,
    required this.contractDetails,
    required this.contractAmount,
    required this.maxHourLimit,
    required this.contractDate,
    required this.contractStatus,
    required this.allowManualHour,
    required this.isHourly,
    required this.isOwner,
    required this.milestones,
    required this.attachments,
    this.owner,
    this.contractor,
    this.logo, // Added logo field
  });

  factory OfferDetailsModel.fromJson(Map<String, dynamic> json) {
    final data = json['contractDetails'];
    final currentMember = json['current_member']?.toString() ?? '';
    final ownerId = data['owner_id']?.toString() ?? '';
    final contractorId = data['contractor_id']?.toString() ?? '';

    return OfferDetailsModel(
      projectTitle: data['project_title'] ?? '',
      contractDetails: data['contract_details'] ?? '',
      contractAmount: data['contract_amount'] ?? '',
      maxHourLimit: data['max_hour_limit'] ?? '',
      contractDate: data['contract_date'] ?? '',
      contractStatus:
      int.tryParse(data['contract_status']?.toString() ?? '0') ?? 0,
      allowManualHour:
      int.tryParse(data['allow_manual_hour']?.toString() ?? '0') ?? 0,
      isHourly: data['is_hourly'] == "1",
      isOwner: currentMember == ownerId,
      milestones: (data['milestone'] as List? ?? [])
          .map((e) => Milestone.fromJson(e))
          .toList(),
      attachments: (data['contract_attachment_data'] as List? ?? [])
          .map((e) => Attachment.fromJson(e))
          .toList(),
      owner: data['owner'] != null ? User.fromJson(data['owner']) : null,
      contractor: data['contractor'] != null ? User.fromJson(data['contractor']) : null,
      logo: json['logo']?.toString(), // Get logo URL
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
      title: json['milestone_title'] ?? '',
      amount: json['milestone_amount'] ?? '',
      dueDate: json['milestone_due_date'] ?? '',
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
      name: json['basename'] ?? '',
      url: json['full_url'] ?? '',
    );
  }
}

class User {
  final String id;
  final String name;
  final String heading;
  final String avgRating;
  final String? avatar; // Added avatar field

  User({
    required this.id,
    required this.name,
    required this.heading,
    required this.avgRating,
    this.avatar, // Optional field
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['member_id']?.toString() ?? '',
      name: json['member_name'] ?? '',
      heading: json['member_heading'] ?? json['organization_name'] ?? '',
      avgRating: json['avg_rating']?.toString() ?? '0.0',
      avatar: json['member_avatar']?.toString(), // Get avatar URL
    );
  }
}