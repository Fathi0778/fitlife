import 'package:material_ui/material_ui.dart';
import '../services/preferences_service.dart';

/// Remembers the chosen theme (light, dark or system) on the device.
class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel({PreferencesService? preferencesService})
      : _preferences = preferencesService ?? PreferencesService();

  final PreferencesService _preferences;
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    try {
      _themeMode = await _preferences.loadThemeMode();
    } catch (_) {
      _themeMode = ThemeMode.light;
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _preferences.saveThemeMode(mode);
  }
}