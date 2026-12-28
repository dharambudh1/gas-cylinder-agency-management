import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _displayFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');

  static String formatDate(DateTime date) => _displayFormat.format(date);

  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String toIsoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static DateTime parseIsoDate(String value) => DateTime.parse(value);
}
