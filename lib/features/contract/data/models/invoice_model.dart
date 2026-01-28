class InvoiceModel {
  final String invoiceId;
  final String invoiceNumber;
  final String invoiceDate;
  final String total;
  final String invoiceStatus;
  final String invoiceUrl;
  final String changeReason;
  final Map<String, dynamic> raw;

  InvoiceModel({
    required this.invoiceId,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.total,
    required this.invoiceStatus,
    required this.invoiceUrl,
    required this.changeReason,
    required this.raw,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      invoiceId: json['invoice_id'] ?? '',
      invoiceNumber: json['invoice_number'] ?? '',
      invoiceDate: json['invoice_date'] ?? '',
      total: json['total'] ?? '',
      invoiceStatus: json['invoice_status'] ?? '',
      invoiceUrl: json['invoice_url'] ?? '',
      changeReason: json['change_reason'] ?? '',
      raw: json,
    );
  }
}
