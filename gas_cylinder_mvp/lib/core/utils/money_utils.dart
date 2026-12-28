import 'package:intl/intl.dart';

class MoneyUtils {
  MoneyUtils._();

  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String formatPaise(int paise) {
    final negative = paise < 0;
    final absPaise = paise.abs();
    final rupees = absPaise / 100.0;
    final formatted = _inrFormat.format(rupees);
    return negative ? '-$formatted' : formatted;
  }

  static String formatPaisePlain(int paise) {
    return (paise / 100.0).toStringAsFixed(2);
  }

  /// Parses a rupee string like "1800" or "1800.50" into exact integer paise.
  static int? parseRupeesToPaise(String input) {
    final cleaned = input.trim().replaceAll(',', '').replaceAll('₹', '');
    if (cleaned.isEmpty) return null;
    final match = RegExp(r'^\d+(\.\d{1,2})?$').firstMatch(cleaned);
    if (match == null) return null;
    final parts = cleaned.split('.');
    final rupees = int.tryParse(parts[0]);
    if (rupees == null) return null;
    final paisePart = parts.length == 2 ? parts[1].padRight(2, '0') : '00';
    final paise = int.tryParse(paisePart);
    if (paise == null) return null;
    return rupees * 100 + paise;
  }
}
