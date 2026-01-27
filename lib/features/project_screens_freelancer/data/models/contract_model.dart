class ContractModel {
  final String projectId;
  final String projectUrl;
  final String projectTitle;
  final String contractId;
  final String contractTitle;
  final String contractAmount;
  final bool isHourly;
  final String contractStatus;
  final String offerBy;
  final String contractDate;
  final bool isEnded;
  final String? contractEndDate;

  ContractModel({
    required this.projectId,
    required this.projectUrl,
    required this.projectTitle,
    required this.contractId,
    required this.contractTitle,
    required this.contractAmount,
    required this.isHourly,
    required this.contractStatus,
    required this.offerBy,
    required this.contractDate,
    required this.isEnded,
    this.contractEndDate,
  });

  factory ContractModel.fromJson(Map<String, dynamic> json) {
    return ContractModel(
      projectId: json['project_id'] ?? '',
      projectUrl: json['project_url'] ?? '',
      projectTitle: json['project_title'] ?? '',
      contractId: json['contract_id'] ?? '',
      contractTitle: json['contract_title'] ?? '',
      contractAmount: json['contract_amount'] ?? '0.00',
      isHourly: json['is_hourly'] == "1",
      contractStatus: json['contract_status'] ?? '',
      offerBy: json['offer_by'] ?? '',
      contractDate: json['contract_date'] ?? '',
      isEnded: json['is_contract_ended'] == "1",
      contractEndDate: json['contract_end_date'],
    );
  }
}
