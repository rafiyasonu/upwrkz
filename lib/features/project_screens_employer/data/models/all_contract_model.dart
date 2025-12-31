class AllContractModel {
  final String title;
  final String amount;
  final bool isHourly;
  final DateTime date;

  /// RAW API VALUES
  final String contractStatusRaw;
  final String contractEndedRaw;

  AllContractModel({
    required this.title,
    required this.amount,
    required this.isHourly,
    required this.date,
    required this.contractStatusRaw,
    required this.contractEndedRaw,
  });

  factory AllContractModel.fromJson(Map<String, dynamic> json) {
    return AllContractModel(
      title: json['contract_title'] ?? '',
      amount: json['contract_amount'] ?? '0',
      isHourly: json['is_hourly'] == "1",
      date: DateTime.parse(json['contract_date']),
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
  String get progressStatus {
    return contractEndedRaw == "1"
        ? "Completed"
        : "In Process";
  }
}
