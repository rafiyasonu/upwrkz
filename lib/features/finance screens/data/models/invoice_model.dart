class InvoiceModel {
  final String invoiceId;
  final String invoiceNumber;
  final String invoiceDate;
  final String total;
  final String invoiceStatus;
  final String invoiceUrl;

  InvoiceModel({
    required this.invoiceId,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.total,
    required this.invoiceStatus,
    required this.invoiceUrl,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      invoiceId: json["invoice_id"] ?? "",
      invoiceNumber: json["invoice_number"] ?? "",
      invoiceDate: json["invoice_date"] ?? "",
      total: json["total"] ?? "0",
      invoiceStatus: json["invoice_status"] ?? "0",
      invoiceUrl: json["invoice_url"] ?? "",
    );
  }

  /// Backend status mapping
  String get statusText {
    switch (invoiceStatus) {
      case "0":
        return "Pending";
      case "1":
        return "Paid";
      case "2":
        return "Rejected";
      default:
        return "Pending";
    }
  }
}
