import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/formatters.dart';

class SettingsProvider extends ChangeNotifier {
  static const _keyBusinessName = 'business_name';
  static const _keyDateFormat = 'date_format';
  static const _keyLanguage = 'language';
  static const kinyarwanda = 'rw';
  static const english = 'en';

  String _businessName = 'My Business';
  String get businessName => _businessName;
  String _dateFormat = 'dd MMM yyyy';
  String get dateFormat => _dateFormat;
  String _language = kinyarwanda;
  String get language => _language;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _businessName = prefs.getString(_keyBusinessName) ?? 'My Business';
    _dateFormat = prefs.getString(_keyDateFormat) ?? 'dd MMM yyyy';
    final savedLanguage = prefs.getString(_keyLanguage);
    _language = savedLanguage == english ? english : kinyarwanda;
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

  Future<void> setLanguage(String language) async {
    if (language != kinyarwanda && language != english) {
      throw ArgumentError.value(language, 'language', 'Unsupported language');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, language);
    _language = language;
    notifyListeners();
  }
}
