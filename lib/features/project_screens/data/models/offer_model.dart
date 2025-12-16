class OfferModel {
  final String projectId;
  final String projectTitle;
  final String contractId;
  final String contractAmount;
  final bool isHourly;
  final String contractStatus;
  final String contractDate;
  final bool isContractEnded;

  OfferModel({
    required this.projectId,
    required this.projectTitle,
    required this.contractId,
    required this.contractAmount,
    required this.isHourly,
    required this.contractStatus,
    required this.contractDate,
    required this.isContractEnded,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      projectId: json['project_id'],
      projectTitle: json['project_title'],
      contractId: json['contract_id'],
      contractAmount: json['contract_amount'],
      isHourly: json['is_hourly'] == "1",
      contractStatus: json['contract_status'],
      contractDate: json['contract_date'],
      isContractEnded: json['is_contract_ended'] == "1",
    );
  }
}
