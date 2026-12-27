import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final DateFormat _displayDateFormat = DateFormat('dd/MM/yyyy');

  static String formatDisplayDate(DateTime date) {
    return _displayDateFormat.format(date);
  }

  static String formatIsoDate(DateTime date) {
    return date.toIso8601String();
  }

  static String formatCurrency(num amount) {
    return '${amount.toStringAsFixed(2)} TK';
  }

  static String formatQuantity(num qty) {
    return qty.toStringAsFixed(2);
  }

  /// Replaces non-ASCII characters so ESC/POS CP1252 printers don't fail.
  static String toPrinterAscii(String text) {
    return text.replaceAll(RegExp(r'[^\x20-\x7E]'), '?');
  }
}
