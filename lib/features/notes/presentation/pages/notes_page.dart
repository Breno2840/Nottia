import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/models/note.dart';
import 'note_editor_page.dart';
import 'trash_page.dart';
import '../../../reminders/presentation/pages/reminders_page.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({required this.onOpenSettings, super.key});

  final VoidCallback onOpenSettings;

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _database = AppDatabase.instance;
  final _searchController = TextEditingController();
  List<Note> _notes = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    try {
      final notes = await _database.getNotes(query: _query);
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível carregar suas notas.')),
      );
    }
  }

  Future<void> _editNote([Note? note]) async {
    final result = await Navigator.of(context).push<
        ({String title, String content, String? drawingData})>(
      MaterialPageRoute(
        builder: (_) => NoteEditorPage(note: note),
      ),
    );
    if (result == null) return;

    final now = DateTime.now();
    final saved = Note(
      id: note?.id ?? now.microsecondsSinceEpoch.toString(),
      title: result.title,
      content: result.content,
      createdAt: note?.createdAt ?? now,
      updatedAt: now,
      isPinned: note?.isPinned ?? false,
      drawingData: result.drawingData,
    );
    await _database.saveNote(saved);
    await _loadNotes();
  }

  Future<void> _deleteNote(Note note) async {
    await _database.moveToTrash(note.id);
    await _loadNotes();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nota movida para a lixeira. Você poderá recuperá-la por 30 dias.')),
    );
  }

  Future<void> _togglePinned(Note note) async {
    await _database.setPinned(note.id, !note.isPinned);
    await _loadNotes();
  }

  String _preview(Note note) {
    final value = note.content.trim();
    return value.isEmpty
        ? (note.drawingData == null ? 'Sem texto' : 'Nota com desenho')
        : value;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nottia',
            style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Lembretes',
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RemindersPage(),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            tooltip: 'Lixeira',
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const TrashPage()),
              );
              await _loadNotes();
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          IconButton(
            tooltip: 'Configurações',
            onPressed: widget.onOpenSettings,
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                _query = value;
                _loadNotes();
              },
              decoration: InputDecoration(
                hintText: 'Pesquisar notas',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar pesquisa',
                        onPressed: () {
                          _searchController.clear();
                          _query = '';
                          _loadNotes();
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _notes.isEmpty
                    ? _EmptyNotes(
                        hasQuery: _query.isNotEmpty,
                        onCreate: () => _editNote(),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: _notes.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final note = _notes[index];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _editNote(note),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    16, 14, 8, 14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  note.title.isEmpty
                                                      ? 'Sem título'
                                                      : note.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              if (note.isPinned)
                                                Icon(Icons.push_pin_rounded,
                                                    size: 16,
                                                    color: colors.primary),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            _preview(note),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme.bodyMedium
                                                ?.copyWith(
                                                  color:
                                                      colors.onSurfaceVariant,
                                                ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            _dateLabel(note.updatedAt),
                                            style: Theme.of(context)
                                                .textTheme.labelSmall
                                                ?.copyWith(
                                                  color:
                                                      colors.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'pin') {
                                          _togglePinned(note);
                                        } else if (value == 'delete') {
                                          _deleteNote(note);
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        PopupMenuItem(
                                          value: 'pin',
                                          child: Text(note.isPinned
                                              ? 'Desafixar'
                                              : 'Fixar'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Excluir'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editNote(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova nota'),
      ),
    );
  }

  String _dateLabel(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      return 'Hoje · ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    }
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes({required this.hasQuery, required this.onCreate});

  final bool hasQuery;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasQuery ? Icons.search_off_rounded : Icons.note_alt_outlined,
              size: 64,
              color: colors.primary,
            ),
            const SizedBox(height: 20),
            Text(
              hasQuery ? 'Nenhuma nota encontrada' : 'Suas ideias começam aqui',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              hasQuery
                  ? 'Tente pesquisar por outro termo.'
                  : 'Crie sua primeira nota e deixe tudo organizado.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            if (!hasQuery) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Criar primeira nota'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
