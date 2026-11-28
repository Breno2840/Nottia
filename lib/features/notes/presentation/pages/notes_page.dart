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
  bool _pinnedOnly = false;
  bool _grid = true;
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
      setState(() { _notes = notes; _loading = false; });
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
      MaterialPageRoute(builder: (_) => NoteEditorPage(note: note)),
    );
    if (result == null) return;
    final now = DateTime.now();
    await _database.saveNote(Note(
      id: note?.id ?? now.microsecondsSinceEpoch.toString(),
      title: result.title,
      content: result.content,
      createdAt: note?.createdAt ?? now,
      updatedAt: now,
      isPinned: note?.isPinned ?? false,
      drawingData: result.drawingData,
    ));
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
    final content = note.content.trim();
    return content.isEmpty
        ? (note.drawingData == null ? 'Sem texto adicionado' : 'Desenho')
        : content;
  }

  String _dateLabel(DateTime date) {
    final value = date.toLocal();
    final now = DateTime.now();
    if (value.year == now.year && value.month == now.month && value.day == now.day) {
      return 'Hoje · ' + value.hour.toString().padLeft(2, '0') + ':' +
          value.minute.toString().padLeft(2, '0');
    }
    return value.day.toString().padLeft(2, '0') + '/' +
        value.month.toString().padLeft(2, '0') + '/' + value.year.toString();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final visible = _pinnedOnly
        ? _notes.where((note) => note.isPinned).toList()
        : _notes;
    final pinnedCount = _notes.where((note) => note.isPinned).length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.auto_awesome_rounded,
                size: 19, color: colors.onPrimaryContainer),
          ),
          const SizedBox(width: 10),
          Text('nottia', style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800, letterSpacing: -0.7)),
        ]),
        actions: [
          IconButton(
            tooltip: _grid ? 'Ver em lista' : 'Ver em grade',
            onPressed: () => setState(() => _grid = !_grid),
            icon: Icon(_grid ? Icons.view_agenda_outlined : Icons.grid_view_rounded),
          ),
          IconButton(
            tooltip: 'Lembretes',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RemindersPage())),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          PopupMenuButton<String>(
            tooltip: 'Mais opções',
            onSelected: (value) async {
              if (value == 'trash') {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const TrashPage()));
                await _loadNotes();
              } else if (value == 'settings') {
                widget.onOpenSettings();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'trash', child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.delete_outline_rounded), title: Text('Lixeira'))),
              PopupMenuItem(value: 'settings', child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.settings_outlined), title: Text('Configurações'))),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Seu espaço, suas ideias.',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800, letterSpacing: -0.6)),
                  const SizedBox(height: 5),
                  Text(
                    _notes.isEmpty ? 'Um lugar tranquilo para organizar o que importa.'
                      : _notes.length.toString() + (_notes.length == 1
                        ? ' nota guardada · tudo no seu ritmo.'
                        : ' notas guardadas · tudo no seu ritmo.'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant)),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) { _query = value; _loadNotes(); },
                    decoration: InputDecoration(
                      hintText: 'Buscar nas suas notas',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty ? null : IconButton(
                        tooltip: 'Limpar pesquisa',
                        onPressed: () {
                          _searchController.clear(); _query = ''; _loadNotes();
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(children: [
                    ChoiceChip(
                      label: const Text('Todas'),
                      selected: !_pinnedOnly,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _pinnedOnly = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text('Fixadas  $pinnedCount'),
                      selected: _pinnedOnly,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _pinnedOnly = true),
                    ),
                    const Spacer(),
                    Text(_grid ? 'GRADE' : 'LISTA',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        letterSpacing: 1.1, fontWeight: FontWeight.w700)),
                  ]),
                ]),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()))
            else if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyNotes(
                  hasQuery: _query.isNotEmpty,
                  pinnedOnly: _pinnedOnly,
                  onCreate: () => _editNote(),
                ))
            else if (_grid)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 112),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisSpacing: 12,
                    crossAxisSpacing: 12, mainAxisExtent: 190),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _NoteCard(
                      note: visible[index], preview: _preview(visible[index]),
                      dateLabel: _dateLabel(visible[index].updatedAt),
                      onTap: () => _editNote(visible[index]),
                      onPin: () => _togglePinned(visible[index]),
                      onDelete: () => _deleteNote(visible[index]),
                      compact: true, index: index),
                    childCount: visible.length),
                ))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 112),
                sliver: SliverList.separated(
                  itemCount: visible.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _NoteCard(
                    note: visible[index], preview: _preview(visible[index]),
                    dateLabel: _dateLabel(visible[index].updatedAt),
                    onTap: () => _editNote(visible[index]),
                    onPin: () => _togglePinned(visible[index]),
                    onDelete: () => _deleteNote(visible[index]),
                    compact: false, index: index),
                )),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editNote(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova nota'),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note, required this.preview, required this.dateLabel,
    required this.onTap, required this.onPin, required this.onDelete,
    required this.compact, required this.index,
  });
  final Note note;
  final String preview;
  final String dateLabel;
  final VoidCallback onTap;
  final VoidCallback onPin;
  final VoidCallback onDelete;
  final bool compact;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final backgrounds = [
      colors.surfaceContainerLow,
      colors.secondaryContainer.withValues(alpha: 0.48),
      colors.tertiaryContainer.withValues(alpha: 0.42),
      colors.surfaceContainerHigh,
    ];
    return Card(
      color: backgrounds[index % backgrounds.length],
      elevation: 0, margin: EdgeInsets.zero, clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(compact ? 13 : 17, 13, 8, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(
                note.title.isEmpty ? 'Sem título' : note.title,
                maxLines: compact ? 2 : 1, overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700, height: 1.2))),
              if (note.isPinned)
                Icon(Icons.push_pin_rounded, size: 16, color: colors.primary),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero, iconSize: 19,
                onSelected: (value) {
                  if (value == 'pin') onPin();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'pin',
                    child: Text(note.isPinned ? 'Desafixar' : 'Fixar nota')),
                  const PopupMenuItem(value: 'delete',
                    child: Text('Mover para lixeira')),
                ],
              ),
            ]),
            const SizedBox(height: 8),
            Expanded(child: Text(preview,
              maxLines: compact ? 4 : 2, overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant, height: 1.4))),
            Row(children: [
              if (note.drawingData != null)
                Padding(padding: const EdgeInsets.only(right: 6),
                  child: Icon(Icons.brush_outlined, size: 14,
                    color: colors.onSurfaceVariant)),
              Expanded(child: Text(dateLabel, maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant))),
              if (!compact)
                Icon(Icons.arrow_outward_rounded, size: 16,
                  color: colors.onSurfaceVariant),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes({
    required this.hasQuery, required this.pinnedOnly, required this.onCreate,
  });
  final bool hasQuery;
  final bool pinnedOnly;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final title = hasQuery ? 'Nada encontrado'
      : pinnedOnly ? 'Nenhuma nota fixada' : 'Suas ideias começam aqui';
    final description = hasQuery ? 'Experimente buscar por outro termo.'
      : pinnedOnly ? 'Fixe as notas importantes para encontrá-las rapidamente.'
      : 'Crie sua primeira nota e dê espaço para suas ideias.';
    return Center(child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 84, height: 84,
          decoration: BoxDecoration(color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(28)),
          child: Icon(hasQuery ? Icons.search_off_rounded : Icons.edit_note_rounded,
            size: 42, color: colors.onPrimaryContainer)),
        const SizedBox(height: 22),
        Text(title, textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(description, textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant)),
        if (!hasQuery && !pinnedOnly) ...[
          const SizedBox(height: 22),
          FilledButton.icon(onPressed: onCreate,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Criar primeira nota')),
        ],
      ]),
    ));
  }
}
