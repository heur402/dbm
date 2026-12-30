import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const _keyBusinessName = 'business_name';

  String _businessName = 'My Business';
  String get businessName => _businessName;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _businessName = prefs.getString(_keyBusinessName) ?? 'My Business';
    notifyListeners();
  }

  Future<void> setBusinessName(String name) async {
    _businessName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBusinessName, name);
    notifyListeners();
  }
}
