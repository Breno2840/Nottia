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

  void _selectPalette(NottiaPalette value) {
    if (value == _palette) return;
    setState(() => _palette = value);
    widget.onPaletteChanged(value);
  }

  void _selectThemeMode(ThemeMode value) {
    if (value == _themeMode) return;
    setState(() => _themeMode = value);
    widget.onThemeModeChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        titleSpacing: 20,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    color: colors.onPrimaryContainer,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Do seu jeito.',
                        style: textTheme.titleLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Personalize a aparência do seu espaço.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onPrimaryContainer.withValues(alpha: 0.82),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _SectionHeading(
            title: 'Aparência',
            subtitle: 'Cores e iluminação do aplicativo',
          ),
          const SizedBox(height: 15),
          Text(
            'Paleta de cores',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Escolha a identidade de cor que acompanha suas notas.',
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 13),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 360 ? 2 : 3;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: NottiaPalette.values.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  mainAxisExtent: 112,
                ),
                itemBuilder: (context, index) {
                  final option = NottiaPalette.values[index];
                  return _PaletteCard(
                    palette: option,
                    selected: option == _palette,
                    brightness: brightness,
                    onTap: () => _selectPalette(option),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 28),
          Text(
            'Modo de aparência',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Defina quando o Nottia deve usar o tema claro ou escuro.',
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _AppearanceModeCard(
                  label: 'Sistema',
                  description: 'Automático',
                  icon: Icons.brightness_auto_rounded,
                  selected: _themeMode == ThemeMode.system,
                  onTap: () => _selectThemeMode(ThemeMode.system),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _AppearanceModeCard(
                  label: 'Claro',
                  description: 'Sempre claro',
                  icon: Icons.light_mode_rounded,
                  selected: _themeMode == ThemeMode.light,
                  onTap: () => _selectThemeMode(ThemeMode.light),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _AppearanceModeCard(
                  label: 'Escuro',
                  description: 'Sempre escuro',
                  icon: Icons.dark_mode_rounded,
                  selected: _themeMode == ThemeMode.dark,
                  onTap: () => _selectThemeMode(ThemeMode.dark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          _SectionHeading(
            title: 'Aplicativo',
            subtitle: 'Informações e detalhes do Nottia',
          ),
          const SizedBox(height: 13),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 7,
              ),
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  color: colors.onSecondaryContainer,
                ),
              ),
              title: const Text('Sobre o Nottia'),
              subtitle: const Text('Versão, créditos, privacidade e licenças'),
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
          const SizedBox(height: 22),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: colors.primary.withValues(alpha: 0.8),
                ),
                const SizedBox(height: 7),
                Text(
                  'Nottia · Seu espaço, suas ideias.',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.45,
              ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard({
    required this.palette,
    required this.selected,
    required this.brightness,
    required this.onTap,
  });

  final NottiaPalette palette;
  final bool selected;
  final Brightness brightness;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(
      seedColor: palette.seedColor,
      brightness: brightness,
    );
    final current = Theme.of(context).colorScheme;

    return Material(
      color: selected ? current.secondaryContainer : current.surfaceContainerLow,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: selected ? current.primary : current.outlineVariant,
              width: selected ? 2 : 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _ColorDot(color: colors.primary, size: 19),
                  const SizedBox(width: 5),
                  _ColorDot(color: colors.secondary, size: 19),
                  const SizedBox(width: 5),
                  _ColorDot(color: colors.tertiary, size: 19),
                  const Spacer(),
                  if (selected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 19,
                      color: current.primary,
                    ),
                ],
              ),
              const Spacer(),
              Text(
                palette.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? current.onSecondaryContainer
                          : current.onSurface,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                selected ? 'Em uso' : 'Selecionar',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: selected
                          ? current.onSecondaryContainer.withValues(alpha: 0.75)
                          : current.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

class _AppearanceModeCard extends StatelessWidget {
  const _AppearanceModeCard({
    required this.label,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: selected ? colors.secondaryContainer : colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 108),
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 1.8 : 0.8,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: selected ? colors.primary : colors.onSurfaceVariant,
                size: 23,
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? colors.onSecondaryContainer : colors.onSurface,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: selected
                          ? colors.onSecondaryContainer.withValues(alpha: 0.75)
                          : colors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
