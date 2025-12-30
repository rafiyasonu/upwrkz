class ContractModel {
  final String projectTitle;
  final String contractAmount;
  final bool isHourly;
  final String contractStatus;
  final String contractDate;
  final bool isEnded;

  ContractModel({
    required this.projectTitle,
    required this.contractAmount,
    required this.isHourly,
    required this.contractStatus,
    required this.contractDate,
    required this.isEnded,
  });

  factory ContractModel.fromJson(Map<String, dynamic> json) {
    return ContractModel(
      projectTitle: json['project_title'],
      contractAmount: json['contract_amount'],
      isHourly: json['is_hourly'] == "1",
      contractStatus: json['contract_status'],
      contractDate: json['contract_date'],
      isEnded: json['is_contract_ended'] == "1",
    );
  }
}
