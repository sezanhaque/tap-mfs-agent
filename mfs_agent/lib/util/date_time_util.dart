import 'package:intl/intl.dart';

class DateTimeUtil {
  static const String DATE_FORMAT_1 = "yyyy-MM-dd";

  static String formatDate(String dateStr, String format) {
    if (dateStr.isEmpty) return "";
    try {
      var date = DateTime.parse(dateStr);
      final DateFormat formatter = DateFormat(DATE_FORMAT_1);
      final String formatted = formatter.format(date);
      print(formatted);
      return formatted;
    } catch (e) {
      print(e);
      return dateStr;
    }
  }

  static String formatDateToString(DateTime date, String format) {
    if (date == null) return "";
    try {
      final DateFormat formatter = DateFormat(DATE_FORMAT_1);
      final String formatted = formatter.format(date);
      print("Formatted Date => $formatted");
      return formatted;
    } catch (e) {
      print(e);
      return "";
    }
  }
}
