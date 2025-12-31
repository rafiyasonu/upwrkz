class MyOffer {
  final String projectId;
  final String projectTitle;
  final String contractId;
  final String contractTitle;
  final String contractAmount;
  final bool isHourly;
  final String contractStatus;
  final String contractDate;
  final bool isContractEnded;

  MyOffer({
    required this.projectId,
    required this.projectTitle,
    required this.contractId,
    required this.contractTitle,
    required this.contractAmount,
    required this.isHourly,
    required this.contractStatus,
    required this.contractDate,
    required this.isContractEnded,
  });

  factory MyOffer.fromJson(Map<String, dynamic> json) {
    return MyOffer(
      projectId: json["project_id"].toString(),
      projectTitle: json["project_title"] ?? "",
      contractId: json["contract_id"].toString(),
      contractTitle: json["contract_title"] ?? "",
      contractAmount: json["contract_amount"] ?? "0",
      isHourly: json["is_hourly"] == "1",
      contractStatus: json["contract_status"].toString(),
      contractDate: json["contract_date"] ?? "",
      isContractEnded: json["is_contract_ended"] == "1",
    );
  }

  /// UI helpers
  String get budget =>
      isHourly ? "\$$contractAmount/hr" : "\$$contractAmount";

  String get statusText {
    switch (contractStatus) {
      case "0":
        return "Pending";
      case "1":
        return "Approved";
      case "2":
        return "Rejected";
      default:
        return "Unknown";
    }
  }
}
