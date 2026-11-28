import 'package:flutter_test/flutter_test.dart';
import 'package:nottia/features/reminders/domain/models/note_reminder.dart';

void main() {
  group('NoteReminder', () {
    test('serializes and restores reminder details', () {
      final reminder = NoteReminder(
        id: 'reminder-1',
        title: 'Revisar anotações',
        scheduledAt: DateTime.utc(2026, 12, 1, 15),
        createdAt: DateTime.utc(2026, 11, 27, 12),
        noteId: 'note-1',
      );

      final restored = NoteReminder.fromMap(reminder.toMap());

      expect(restored.id, reminder.id);
      expect(restored.title, reminder.title);
      expect(restored.scheduledAt, reminder.scheduledAt);
      expect(restored.noteId, reminder.noteId);
      expect(restored.isCompleted, isFalse);
    });

    test('preserves completion state', () {
      final reminder = NoteReminder(
        id: 'reminder-2',
        title: 'Ligar',
        scheduledAt: DateTime.utc(2026, 12, 2),
        createdAt: DateTime.utc(2026, 11, 27),
        isCompleted: true,
      );

      expect(
        NoteReminder.fromMap(reminder.toMap()).isCompleted,
        isTrue,
      );
    });
  });
}
