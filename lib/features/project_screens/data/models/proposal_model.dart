class ProposalModel {
  final String projectId;
  final String title;
  final String postedDate;
  final bool isHourly;
  final String? budget;
  final String bidAmount;
  final String bidDate;
  final bool isHired;

  ProposalModel({
    required this.projectId,
    required this.title,
    required this.postedDate,
    required this.isHourly,
    required this.budget,
    required this.bidAmount,
    required this.bidDate,
    required this.isHired,
  });

  factory ProposalModel.fromJson(Map<String, dynamic> json) {
    return ProposalModel(
      projectId: json['project_id'],
      title: json['project_title'],
      postedDate: json['project_posted_date'],
      isHourly: json['is_hourly'] == "1",
      budget: json['budget'],
      bidAmount: json['bid_amount'],
      bidDate: json['bid_date'],
      isHired: json['is_hired'] == "1",
    );
  }
}

