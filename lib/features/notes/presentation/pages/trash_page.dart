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
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notes = await _database.getTrash();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  Future<void> _confirmEmpty() async {
    if (_notes.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Esvaziar lixeira?'),
        content: const Text(
          'Todas as notas na lixeira serão excluídas permanentemente. '
          'Essa ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Esvaziar'),
          ),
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
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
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
      const SnackBar(content: Text('Nota restaurada.')),
    );
  }

  String _remainingLabel(Note note) {
    final deletedAt = note.deletedAt;
    if (deletedAt == null) return 'Exclusão automática em até 30 dias';
    final expiresAt = deletedAt.toLocal().add(const Duration(days: 30));
    final remaining = expiresAt.difference(DateTime.now()).inDays;
    if (remaining <= 0) return 'Exclusão automática em breve';
    return remaining == 1
        ? 'Falta 1 dia para a exclusão definitiva'
        : 'Faltam $remaining dias para a exclusão definitiva';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lixeira'),
        actions: [
          TextButton(
            onPressed: _notes.isEmpty ? null : _confirmEmpty,
            child: const Text('Esvaziar'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 64,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'A lixeira está vazia',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Notas excluídas ficarão aqui por 30 dias antes '
                          'da remoção definitiva.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _notes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final note = _notes[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.title.isEmpty ? 'Sem título' : note.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (note.content.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Text(
                                note.content,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              _remainingLabel(note),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _restore(note),
                                  icon: const Icon(Icons.restore_rounded),
                                  label: const Text('Restaurar'),
                                ),
                                IconButton(
                                  tooltip: 'Excluir definitivamente',
                                  onPressed: () => _deletePermanently(note),
                                  icon: const Icon(Icons.delete_forever_outlined),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
