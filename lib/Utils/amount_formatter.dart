class AmountFormatter {
  /// Formats amount to 2 decimal places
  /// Example: "500.0000" → "500.00"
  ///          "12.2"     → "12.20"
  static String twoDecimal(String value) {
    final amount = double.tryParse(value) ?? 0.0;
    return amount.toStringAsFixed(2);
  }

  /// Optional: with currency symbol
  static String withCurrency(String value, {String symbol = "₹"}) {
    final amount = double.tryParse(value) ?? 0.0;
    return "$symbol ${amount.toStringAsFixed(2)}";
  }
}
