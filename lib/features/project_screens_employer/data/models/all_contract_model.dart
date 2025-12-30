class AllContractModel {
  final String title;
  final String amount;
  final bool isHourly;
  final String status;
  final DateTime date;

  AllContractModel({
    required this.title,
    required this.amount,
    required this.isHourly,
    required this.status,
    required this.date,
  });

  factory AllContractModel.fromJson(Map<String, dynamic> json) {
    return AllContractModel(
      title: json['contract_title'] ?? '',
      amount: json['contract_amount'] ?? '0',
      isHourly: json['is_hourly'] == "1",
      status: _mapStatus(json['is_contract_ended']),
      date: DateTime.parse(json['contract_date']),
    );
  }

  static String _mapStatus(String? ended) {
    if (ended == "1") return "Completed";
    return "In Progress";
  }
}
