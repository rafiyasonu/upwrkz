class OfferDetailEmployerModel {
  final String contractId;
  final String projectTitle;
  final String contractDetails;
  final double contractAmount;
  final double maxHourLimit;
  final String contractDate;
  final int contractStatus;
  final int allowManualHour;
  final List<Milestone> milestones;
  final List<Attachment> attachments;

  OfferDetailEmployerModel({
    required this.contractId,
    required this.projectTitle,
    required this.contractDetails,
    required this.contractAmount,
    required this.maxHourLimit,
    required this.contractDate,
    required this.contractStatus,
    required this.allowManualHour,
    required this.milestones,
    required this.attachments,
  });

  factory OfferDetailEmployerModel.fromJson(Map<String, dynamic> json) {
    final data = json['contractDetails'];

    return OfferDetailEmployerModel(
      contractId: data['contract_id'] ?? '',
      projectTitle: data['project_title'] ?? '',
      contractDetails: data['contract_details'] ?? '',
      contractAmount:
      double.tryParse(data['contract_amount'] ?? '0') ?? 0,
      maxHourLimit:
      double.tryParse(data['max_hour_limit'] ?? '0') ?? 0,
      contractDate: data['contract_date'] ?? '',
      contractStatus:
      int.tryParse(data['contract_status'] ?? '0') ?? 0,
      allowManualHour:
      int.tryParse(data['allow_manual_hour'] ?? '0') ?? 0,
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