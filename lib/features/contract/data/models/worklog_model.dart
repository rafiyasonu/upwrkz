class WorkLog {
  final String logId;
  final String title;
  final String startTime;
  final String endTime;
  final String regDate;
  final int totalMinutes;
  final String rejectReason;
  final String status;
  final String details;
  final String? invoiceId;

  WorkLog({
    required this.logId,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.regDate,
    required this.totalMinutes,
    required this.rejectReason,
    required this.status,
    required this.details,
    this.invoiceId,
  });

  factory WorkLog.fromJson(Map<String, dynamic> json) {
    return WorkLog(
      logId: json['log_id']?.toString() ?? '',
      title: json['log_title'] ?? '',
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      regDate: json['reg_date'] ?? '',
      totalMinutes: int.tryParse(json['total_time_worked'] ?? '0') ?? 0,
      rejectReason: json['reject_reason'] ?? '',
      status: json['log_status']?.toString() ?? '0',
      details: json['log_details'] ?? '',
      invoiceId: json['invoice_id']?.toString(),
    );
  }

  /// Helpers
  bool get isPending => status == "0";
  bool get isApproved => status == "1";
  bool get isRejected => status == "2";

  String get formattedDuration {
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    return "${h}hr ${m}min";
  }
}
