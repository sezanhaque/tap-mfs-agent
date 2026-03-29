import 'package:intl/intl.dart';

class DateTimeUtil {
  static const String DATE_FORMAT_1 = 'yyyy-MM-dd';
  static const String DATE_FORMAT_2 = 'yyyy/MM/dd';
  static const String DATE_TIME_FORMAT_1 = 'dd/MM/yyyy h:mm a';
  static const String DATE_TIME_FORMAT_2 = 'yyyy-MM-dd h:mm a';

  /// Ex: 06 Mar 2024 02:48 PM
  static const String DATE_TIME_FORMAT_3 = 'dd MMM yyyy hh:mm a';
  static const String TIME_FORMAT_1 = 'jm';

  static String formatDate(String dateStr, String toFormat, String fromFormat) {
    if (dateStr.isEmpty) return "";
    try {
      var date = DateFormat(fromFormat).parse(dateStr);
      final DateFormat formatter = DateFormat(DATE_FORMAT_1);
      final String formatted = formatter.format(date);
      print(formatted);
      return formatted;
    } catch (e) {
      print(e);
      return dateStr;
    }
  }

  static String formatDateToString({
    required DateTime date,
    String format = DATE_FORMAT_1,
  }) {
    try {
      final DateFormat formatter = DateFormat(format);
      final String formatted = formatter.format(date);
      print("Formatted Date => $formatted");
      return formatted;
    } catch (e) {
      print(e);
      return "";
    }
  }

  /// tryParse returns null if the string doesn't match ISO 8601
  static bool isIsoDate(String input) {
    return DateTime.tryParse(input) != null;
  }

  static List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// * String getCurrentDateTime
  /// * param {DateTime} date
  /// * param {String} format
  /// * returns {String} formattedDate Ex: "05/08/2022 12:34 AM"
  static String getCurrentDateTime({DateTime? date, String? format}) {
    if (date == null) return "";
    try {
      final DateFormat formatter = DateFormat(format);
      String formatted = formatter.format(date);
      return formatted;
    } catch (e) {
      print(e);
      return "";
    }
  }
}
