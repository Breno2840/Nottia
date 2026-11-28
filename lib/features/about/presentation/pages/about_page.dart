import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Sobre o Nottia')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 20),
          Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                Icons.auto_awesome_mosaic_rounded,
                size: 46,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Nottia',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Suas ideias, do seu jeito.',
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Chip(
              avatar: const Icon(Icons.info_outline_rounded, size: 18),
              label: const Text('Versão 0.1.0 · Em desenvolvimento'),
            ),
          ),
          const SizedBox(height: 34),
          Text('Desenvolvido por', style: textTheme.labelLarge,
              textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            'Breno2840',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 28),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.code_rounded),
            title: const Text('Projeto independente'),
            subtitle: const Text('Criado com Flutter'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lock_outline_rounded),
            title: const Text('Privacidade em primeiro lugar'),
            subtitle: const Text(
              'O Nottia está sendo desenvolvido com foco em uso local e offline.',
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '© 2026 Breno2840. Todos os direitos reservados.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
