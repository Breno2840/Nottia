import 'package:flutter/material.dart';

import '../core/preferences/app_preferences.dart';
import '../core/theme/app_theme.dart';
import '../features/notes/presentation/pages/notes_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';

class NottiaApp extends StatefulWidget {
  const NottiaApp({super.key});

  @override
  State<NottiaApp> createState() => _NottiaAppState();
}

class _NottiaAppState extends State<NottiaApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  NottiaPalette _palette = NottiaPalette.lavender;
  ThemeMode _themeMode = ThemeMode.system;
  bool _preferencesLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final saved = await AppPreferences.load();
      if (!mounted) return;
      setState(() {
        _palette = saved.palette;
        _themeMode = ThemeMode.values[saved.themeMode];
        _preferencesLoaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _preferencesLoaded = true);
    }
  }

  void _setPalette(NottiaPalette value) {
    setState(() => _palette = value);
    AppPreferences.savePalette(value);
  }

  void _setThemeMode(ThemeMode value) {
    setState(() => _themeMode = value);
    AppPreferences.saveThemeMode(value.index);
  }

  void _openSettings() {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsPage(
          palette: _palette,
          themeMode: _themeMode,
          onPaletteChanged: _setPalette,
          onThemeModeChanged: _setThemeMode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Nottia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(_palette),
      darkTheme: AppTheme.dark(_palette),
      themeMode: _themeMode,
      home: !_preferencesLoaded
          ? const _AppLoadingPage()
          : NotesPage(onOpenSettings: _openSettings),
    );
  }
}

class _AppLoadingPage extends StatelessWidget {
  const _AppLoadingPage();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}
