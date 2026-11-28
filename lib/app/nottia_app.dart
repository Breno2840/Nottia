import 'package:flutter/material.dart';

import '../features/notes/presentation/pages/notes_page.dart';
import '../core/theme/app_theme.dart';

class NottiaApp extends StatelessWidget {
  const NottiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nottia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const NotesPage(),
    );
  }
}
