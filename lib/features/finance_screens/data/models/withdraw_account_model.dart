class WithdrawAccount {
  final String accountId;
  final String memberId;
  final String paymentType;
  final String accountHeading;
  final Map<String, dynamic> details;

  WithdrawAccount({
    required this.accountId,
    required this.memberId,
    required this.paymentType,
    required this.accountHeading,
    required this.details,
  });

  factory WithdrawAccount.fromJson(Map<String, dynamic> json) {
    return WithdrawAccount(
      accountId: json['account_id']?.toString() ?? '',
      memberId: json['member_id']?.toString() ?? '',
      paymentType: json['payment_type'] ?? '',
      accountHeading: json['account_heading'] ?? '',
      details: json['acount_details'] ?? {}, // API has typo "acount_details"
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'account_id': accountId,
      'member_id': memberId,
      'payment_type': paymentType,
      'account_heading': accountHeading,
      'acount_details': details,
    };
  }
}