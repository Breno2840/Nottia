import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/models/note.dart';

class TrashPage extends StatefulWidget {
  const TrashPage({super.key});
  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage> {
  final _database = AppDatabase.instance;
  List<Note> _notes = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final notes = await _database.getTrash();
    if (!mounted) return;
    setState(() { _notes = notes; _loading = false; });
  }

  Future<void> _confirmEmpty() async {
    if (_notes.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Esvaziar lixeira?'),
        content: const Text(
          'Todas as notas serão excluídas permanentemente. Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('Esvaziar')),
        ],
      ),
    );
    if (confirmed != true) return;
    await _database.emptyTrash();
    await _load();
  }

  Future<void> _deletePermanently(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir definitivamente?'),
        content: const Text('Esta nota não poderá ser recuperada.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmed != true) return;
    await _database.deletePermanently(note.id);
    await _load();
  }

  Future<void> _restore(Note note) async {
    await _database.restoreNote(note.id);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nota restaurada.')));
  }

  String _remainingLabel(Note note) {
    final deletedAt = note.deletedAt;
    if (deletedAt == null) return 'Expira em até 30 dias';
    final expires = deletedAt.toLocal().add(const Duration(days: 30));
    final remaining = expires.difference(DateTime.now()).inDays;
    if (remaining <= 0) return 'Exclusão automática em breve';
    return remaining == 1 ? 'Mais 1 dia na lixeira'
      : 'Mais ' + remaining.toString() + ' dias na lixeira';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lixeira'),
        actions: [
          TextButton(onPressed: _notes.isEmpty ? null : _confirmEmpty,
            child: const Text('Esvaziar')),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _notes.isEmpty
          ? Center(child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 84, height: 84,
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(28)),
                  child: Icon(Icons.delete_outline_rounded, size: 42,
                    color: colors.onSecondaryContainer)),
                const SizedBox(height: 20),
                Text('Tudo em ordem por aqui',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  'Notas removidas ficam guardadas aqui por 30 dias. Você pode restaurá-las ou excluí-las antes.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant, height: 1.45)),
              ]),
            ))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
              itemCount: _notes.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) return Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                  child: Text(
                    _notes.length.toString() + (_notes.length == 1
                      ? ' nota aguardando exclusão'
                      : ' notas aguardando exclusão'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant)));
                final note = _notes[index - 1];
                return Card(child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 15, 12, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.note_alt_outlined, size: 18,
                          color: colors.primary),
                        const SizedBox(width: 8),
                        Expanded(child: Text(
                          note.title.isEmpty ? 'Sem título' : note.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700))),
                      ]),
                      if (note.content.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(note.content, maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant)),
                      ],
                      const SizedBox(height: 12),
                      Row(children: [
                        Icon(Icons.schedule_rounded, size: 15,
                          color: colors.onSurfaceVariant),
                        const SizedBox(width: 5),
                        Expanded(child: Text(_remainingLabel(note),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant))),
                        TextButton(onPressed: () => _restore(note),
                          child: const Text('Restaurar')),
                        IconButton(
                          tooltip: 'Excluir definitivamente',
                          onPressed: () => _deletePermanently(note),
                          icon: Icon(Icons.delete_forever_outlined,
                            color: colors.error)),
                      ]),
                    ],
                  ),
                ));
              },
            ),
    );
  }
}
