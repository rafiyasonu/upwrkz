class WithdrawAccount {
  final String accountId;
  final String paymentType; // paypal | bank
  final String accountHeading;
  final Map<String, dynamic> details;

  WithdrawAccount({
    required this.accountId,
    required this.paymentType,
    required this.accountHeading,
    required this.details,
  });

  factory WithdrawAccount.fromJson(Map<String, dynamic> json) {
    return WithdrawAccount(
      accountId: json['account_id'],
      paymentType: json['payment_type'],
      accountHeading: json['account_heading'],
      details: json['acount_details'] ?? {},
    );
  }
}