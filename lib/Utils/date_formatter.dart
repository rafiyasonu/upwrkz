import 'package:intl/intl.dart';

class DateFormatter {
  /// dd/MM/yyyy hh:mm am/pm
  static String formatDateTime(String? dateString) {
    if (dateString == null || dateString.isEmpty) return "";

    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd/MM/yyyy h:mma')
          .format(date)
          .toLowerCase();
    } catch (e) {
      return dateString;
    }
  }
}
