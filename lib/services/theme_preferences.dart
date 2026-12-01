import 'package:shared_preferences/shared_preferences.dart';

class ThemePreferences {
  static const _key = 'notpadd.darkMode';

  static Future<bool?> readDarkMode() async {
    try {
      return await SharedPreferencesAsync().getBool(_key);
    } catch (_) {
      return null;
    }
  }

  static Future<void> writeDarkMode(bool dark) =>
      SharedPreferencesAsync().setBool(_key, dark);
}
