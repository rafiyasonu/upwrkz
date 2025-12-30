enum OfferStatus { pending, approved, rejected }

class OfferModel {
  final String projectId;
  final String projectTitle;
  final String offerId;
  final double contractAmount;
  final bool isHourly;
  final OfferStatus status;
  final String contractDate;
  final bool isContractEnded;

  OfferModel({
    required this.projectId,
    required this.projectTitle,
    required this.offerId,
    required this.contractAmount,
    required this.isHourly,
    required this.status,
    required this.contractDate,
    required this.isContractEnded,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      projectId: json['project_id'] ?? '',
      projectTitle: json['project_title'] ?? '',
      offerId: json['contract_id'] ?? '',
      contractAmount:
      double.tryParse(json['contract_amount'] ?? '0') ?? 0,
      isHourly: json['is_hourly'] == "1",
      status: _parseStatus(json['contract_status']),
      contractDate: json['contract_date'] ?? '',
      isContractEnded: json['is_contract_ended'] == "1",
    );
  }

  static OfferStatus _parseStatus(String? value) {
    switch (value) {
      case "1":
        return OfferStatus.approved;
      case "2":
        return OfferStatus.rejected;
      default:
        return OfferStatus.pending;
    }
  }
}
