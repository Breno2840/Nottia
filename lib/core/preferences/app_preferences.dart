import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class AppPreferences {
  AppPreferences._();

  static const _paletteKey = 'appearance.palette';
  static const _themeModeKey = 'appearance.theme_mode';

  static Future<({NottiaPalette palette, int themeMode})> load() async {
    final prefs = await SharedPreferences.getInstance();
    final paletteIndex = prefs.getInt(_paletteKey) ?? 0;
    final themeMode = prefs.getInt(_themeModeKey) ?? 0;
    return (
      palette: NottiaPalette.values[
          paletteIndex.clamp(0, NottiaPalette.values.length - 1)],
      themeMode: themeMode.clamp(0, 2),
    );
  }

  static Future<void> savePalette(NottiaPalette palette) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_paletteKey, palette.index);
  }

  static Future<void> saveThemeMode(int mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, mode);
  }
}
