import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../about/presentation/pages/about_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    required this.palette,
    required this.themeMode,
    required this.onPaletteChanged,
    required this.onThemeModeChanged,
    super.key,
  });

  final NottiaPalette palette;
  final ThemeMode themeMode;
  final ValueChanged<NottiaPalette> onPaletteChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late NottiaPalette _palette;
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _palette = widget.palette;
    _themeMode = widget.themeMode;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Aparência', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Personalize as cores e o modo de exibição do Nottia.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 18),
          Text('Tema de cores', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final option in NottiaPalette.values)
                  RadioListTile<NottiaPalette>(
                    value: option,
                    groupValue: _palette,
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _palette = value);
                      widget.onPaletteChanged(value);
                    },
                    title: Text(option.label),
                    secondary: CircleAvatar(
                      radius: 13,
                      backgroundColor: option.seedColor,
                    ),
                    activeColor: colors.primary,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Modo de exibição',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto_rounded),
                label: Text('Sistema'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_rounded),
                label: Text('Claro'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_rounded),
                label: Text('Escuro'),
              ),
            ],
            selected: {_themeMode},
            onSelectionChanged: (selection) {
              final value = selection.first;
              setState(() => _themeMode = value);
              widget.onThemeModeChanged(value);
            },
          ),
          const SizedBox(height: 28),
          Text('Aplicativo', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('Sobre o Nottia'),
              subtitle: const Text('Versão, créditos e informações'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AboutPage(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Mais opções serão adicionadas conforme os recursos do aplicativo '
            'forem implementados.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
