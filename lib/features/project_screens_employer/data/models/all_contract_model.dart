class AllContractModel {
  /// ---------------- BASIC DISPLAY ----------------
  final String title;
  final String amount;
  final bool isHourly;
  final DateTime date;

  /// ---------------- FULL API DATA ----------------
  final String projectId;
  final String projectUrl;
  final String projectTitle;
  final String contractId;
  final String offerBy;
  final String? contractEndDate;

  /// RAW API VALUES
  final String contractStatusRaw;
  final String contractEndedRaw;

  AllContractModel({
    required this.title,
    required this.amount,
    required this.isHourly,
    required this.date,
    required this.projectId,
    required this.projectUrl,
    required this.projectTitle,
    required this.contractId,
    required this.offerBy,
    required this.contractStatusRaw,
    required this.contractEndedRaw,
    this.contractEndDate,
  });

  factory AllContractModel.fromJson(Map<String, dynamic> json) {
    return AllContractModel(
      /// UI fields
      title: json['contract_title'] ?? '',
      amount: json['contract_amount'] ?? '0',
      isHourly: json['is_hourly'] == "1",
      date: DateTime.tryParse(json['contract_date'] ?? '') ?? DateTime.now(),

      /// Full API mapping
      projectId: json['project_id'] ?? '',
      projectUrl: json['project_url'] ?? '',
      projectTitle: json['project_title'] ?? '',
      contractId: json['contract_id'] ?? '',
      offerBy: json['offer_by'] ?? '',
      contractEndDate: json['contract_end_date'],

      /// Raw values
      contractStatusRaw: json['contract_status'] ?? '0',
      contractEndedRaw: json['is_contract_ended'] ?? '0',
    );
  }

  /// ---------------- APPROVAL STATUS ----------------
  String get contractStatus {
    switch (contractStatusRaw) {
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

  /// ---------------- PROGRESS STATUS ----------------
  String get progressStatus =>
      contractEndedRaw == "1" ? "Completed" : "In Process";
}
