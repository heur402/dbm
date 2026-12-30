import 'package:intl/intl.dart';

class Formatters {
  static final _currency = NumberFormat('#,##0', 'en_US');
  static String _datePattern = 'dd MMM yyyy';
  static final _shortDate = DateFormat('dd MMM');

  static String amount(int rwf) => '${_currency.format(rwf)} RWF';
  static String amountCompact(int rwf) => _currency.format(rwf);
  static void setDatePattern(String pattern) {
    _datePattern = pattern;
  }

  static String date(DateTime dt) => DateFormat(_datePattern).format(dt);
  static String dateTime(DateTime dt) =>
      DateFormat('$_datePattern, HH:mm').format(dt);
  static String shortDate(DateTime dt) => _shortDate.format(dt);
  static String dateForFile(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  static String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String reference(String prefix) {
    final now = DateTime.now();
    return '$prefix-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(7)}';
  }
}
