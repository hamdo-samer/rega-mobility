import 'package:shared_preferences/shared_preferences.dart';

class LocalePreferences {
  static const String _localeKey = 'app_locale_code';

  static Future<String?> getSavedLocaleCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_localeKey);
  }

  static Future<void> saveLocaleCode(String localeCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, localeCode);
  }
}
