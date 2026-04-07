class ProposalModel {
  final String projectId;
  final String title;
  final String postedDate;
  final bool isHourly;
  final String? budget;
  final String bidAmount;
  final String bidDate;
  final bool isHired;
  final bool isFixed;

  ProposalModel({
    required this.projectId,
    required this.title,
    required this.postedDate,
    required this.isHourly,
    required this.budget,
    required this.bidAmount,
    required this.bidDate,
    required this.isHired,
    required this.isFixed,
  });

  factory ProposalModel.fromJson(Map<String, dynamic> json) {
    return ProposalModel(
      projectId: json['project_id']?.toString() ?? '',
      title: json['project_title']?.toString() ?? '',
      postedDate: json['project_posted_date']?.toString() ?? '',
      isHourly: json['is_hourly']?.toString() == "1",
      isFixed: json['is_fixed']?.toString() == "1",
      budget: json['budget']?.toString(),
      bidAmount: json['bid_amount']?.toString() ?? '',
      bidDate: json['bid_date']?.toString() ?? '',
      isHired: json['is_hired']?.toString() == "1",
    );
  }
}

