import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/notifications/reminder_notification_service.dart';
import '../../../notes/domain/models/note.dart';
import '../../domain/models/note_reminder.dart';

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  final _database = AppDatabase.instance;
  List<NoteReminder> _reminders = [];
  List<Note> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final values = await Future.wait([
        _database.getReminders(),
        _database.getNotes(),
      ]);
      if (!mounted) return;
      setState(() {
        _reminders = values[0] as List<NoteReminder>;
        _notes = values[1] as List<Note>;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível carregar os lembretes.')),
      );
    }
  }

  Note? _findNote(String? id) {
    if (id == null) return null;
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  Future<void> _createReminder([NoteReminder? existing]) async {
    final titleController = TextEditingController(text: existing?.title ?? '');
    DateTime selected = existing?.scheduledAt ?? DateTime.now().add(const Duration(hours: 1));
    String? noteId = existing?.noteId;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text(existing == null ? 'Novo lembrete' : 'Editar lembrete'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'O que você precisa lembrar?',
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: const Text('Data'),
                  subtitle: Text(_date(selected)),
                  onTap: () async {
                    final value = await showDatePicker(
                      context: context,
                      initialDate: selected,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (value != null) {
                      refresh(() => selected = DateTime(
                        value.year, value.month, value.day,
                        selected.hour, selected.minute,
                      ));
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule_rounded),
                  title: const Text('Horário'),
                  subtitle: Text(_time(selected)),
                  onTap: () async {
                    final value = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(selected),
                    );
                    if (value != null) {
                      refresh(() => selected = DateTime(
                        selected.year, selected.month, selected.day,
                        value.hour, value.minute,
                      ));
                    }
                  },
                ),
                if (_notes.isNotEmpty)
                  DropdownButtonFormField<String?>(
                    value: noteId,
                    decoration: const InputDecoration(labelText: 'Vincular a uma nota (opcional)'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null, child: Text('Sem nota associada'),
                      ),
                      ..._notes.map((note) => DropdownMenuItem<String?>(
                        value: note.id,
                        child: Text(note.title.isEmpty ? 'Sem título' : note.title,
                          overflow: TextOverflow.ellipsis),
                      )),
                    ],
                    onChanged: (value) => refresh(() => noteId = value),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(existing == null ? 'Agendar' : 'Salvar'),
            ),
          ],
        ),
      ),
    );

    if (result != true) {
      titleController.dispose();
      return;
    }

    final title = titleController.text.trim();
    titleController.dispose();
    if (title.isEmpty || !selected.isAfter(DateTime.now())) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Informe um título e um horário futuro.')),
        );
      }
      return;
    }

    final id = existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString();
    final reminder = NoteReminder(
      id: id,
      title: title,
      scheduledAt: selected,
      createdAt: existing?.createdAt ?? DateTime.now(),
      noteId: noteId,
      isCompleted: false,
    );

    final service = ReminderNotificationService.instance;
    var saved = false;
    try {
      final granted = await service.requestPermissions();
      if (!granted) {
        throw StateError('Permita notificações para receber seus lembretes.');
      }
      if (existing != null) await service.cancel(existing.id);
      await _database.saveReminder(reminder);
      saved = true;
      await service.schedule(
        id: id,
        title: title,
        scheduledAt: selected,
        noteTitle: _findNote(noteId)?.title,
      );
      await _load();
    } catch (error) {
      await service.cancel(id);
      if (saved) {
        if (existing == null) {
          await _database.deleteReminder(id);
        } else {
          await _database.saveReminder(existing);
          if (!existing.isCompleted && existing.scheduledAt.isAfter(DateTime.now())) {
            await service.schedule(id: existing.id, title: existing.title, scheduledAt: existing.scheduledAt);
          }
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível agendar: $error')),
      );
    }
  }

  Future<void> _toggle(NoteReminder reminder, bool completed) async {
    await _database.setReminderCompleted(reminder.id, completed);
    if (completed) {
      await ReminderNotificationService.instance.cancel(reminder.id);
    } else if (reminder.scheduledAt.isAfter(DateTime.now())) {
      await ReminderNotificationService.instance.schedule(
        id: reminder.id,
        title: reminder.title,
        scheduledAt: reminder.scheduledAt,
      );
    }
    await _load();
  }

  Future<void> _delete(NoteReminder reminder) async {
    await ReminderNotificationService.instance.cancel(reminder.id);
    await _database.deleteReminder(reminder.id);
    await _load();
  }

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

  String _time(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lembretes')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _reminders.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.notifications_none_rounded, size: 58),
                        const SizedBox(height: 16),
                        Text('Nenhum lembrete ainda',
                          style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        const Text('Crie um lembrete para não esquecer de suas ideias e tarefas.',
                          textAlign: TextAlign.center),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _createReminder,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Criar lembrete'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _reminders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final reminder = _reminders[index];
                    final linked = _findNote(reminder.noteId);
                    return Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: reminder.isCompleted,
                          onChanged: (value) => _toggle(reminder, value ?? false),
                        ),
                        title: Text(reminder.title,
                          style: TextStyle(
                            decoration: reminder.isCompleted
                                ? TextDecoration.lineThrough : null,
                          )),
                        subtitle: Text(
                          '${_date(reminder.scheduledAt.toLocal())} · ${_time(reminder.scheduledAt.toLocal())}'
                          '${linked == null ? '' : '\nNota: ${linked.title.isEmpty ? 'Sem título' : linked.title}'}',
                        ),
                        isThreeLine: linked != null,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') _createReminder(reminder);
                            if (value == 'delete') _delete(reminder);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Editar')),
                            PopupMenuItem(value: 'delete', child: Text('Excluir')),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: _reminders.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _createReminder,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Novo lembrete'),
            ),
    );
  }
}
