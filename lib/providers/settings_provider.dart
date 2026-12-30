import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/formatters.dart';

class SettingsProvider extends ChangeNotifier {
  static const _keyBusinessName = 'business_name';
  static const _keyDateFormat = 'date_format';

  String _businessName = 'My Business';
  String get businessName => _businessName;
  String _dateFormat = 'dd MMM yyyy';
  String get dateFormat => _dateFormat;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _businessName = prefs.getString(_keyBusinessName) ?? 'My Business';
    _dateFormat = prefs.getString(_keyDateFormat) ?? 'dd MMM yyyy';
    Formatters.setDatePattern(_dateFormat);
    notifyListeners();
  }

  Future<void> setBusinessName(String name) async {
    _businessName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBusinessName, name);
    notifyListeners();
  }

  Future<void> setDateFormat(String pattern) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDateFormat, pattern);
    _dateFormat = pattern;
    Formatters.setDatePattern(pattern);
    notifyListeners();
  }
}
