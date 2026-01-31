import 'package:intl/intl.dart';

class DateFormatter {
  /// Chat list date format:
  /// Today | Yesterday | 23 Jan 2026
  static String formatDateTime(String? dateString) {
    if (dateString == null || dateString.isEmpty) return "";

    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();

      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final messageDate = DateTime(date.year, date.month, date.day);

      if (messageDate == today) {
        return "Today";
      } else if (messageDate == yesterday) {
        return "Yesterday";
      } else {
        return DateFormat('dd MMM yyyy').format(date);
      }
    } catch (e) {
      return dateString;
    }
  }
}
