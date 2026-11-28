import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/notes/presentation/pages/notes_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';

class NottiaApp extends StatefulWidget {
  const NottiaApp({super.key});

  @override
  State<NottiaApp> createState() => _NottiaAppState();
}

class _NottiaAppState extends State<NottiaApp> {
  NottiaPalette _palette = NottiaPalette.lavender;
  ThemeMode _themeMode = ThemeMode.system;

  void _setPalette(NottiaPalette value) {
    setState(() => _palette = value);
  }

  void _setThemeMode(ThemeMode value) {
    setState(() => _themeMode = value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nottia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(_palette),
      darkTheme: AppTheme.dark(_palette),
      themeMode: _themeMode,
      home: NotesPage(
        onOpenSettings: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SettingsPage(
                palette: _palette,
                themeMode: _themeMode,
                onPaletteChanged: _setPalette,
                onThemeModeChanged: _setThemeMode,
              ),
            ),
          );
        },
      ),
    );
  }
}
