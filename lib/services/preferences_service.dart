import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores small device settings (not user health data) on the phone.
class PreferencesService {
  PreferencesService({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  static const String _themeKey = 'theme_mode';

  Future<ThemeMode> loadThemeMode() async {
    final value = await _preferences.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.light,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) {
    return _preferences.setString(_themeKey, mode.name);
  }
}