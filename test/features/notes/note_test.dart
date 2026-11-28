import 'package:flutter_test/flutter_test.dart';
import 'package:nottia/features/notes/domain/models/note.dart';

void main() {
  group('Note serialization', () {
    test('converts a note to and from a database map', () {
      final created = DateTime.utc(2026, 11, 27, 12);
      final updated = DateTime.utc(2026, 11, 28, 9);
      final note = Note(
        id: 'note-1',
        title: 'Ideia',
        content: 'Minha primeira nota',
        createdAt: created,
        updatedAt: updated,
        isPinned: true,
      );

      final restored = Note.fromMap(note.toMap());

      expect(restored.id, note.id);
      expect(restored.title, note.title);
      expect(restored.content, note.content);
      expect(restored.createdAt, created);
      expect(restored.updatedAt, updated);
      expect(restored.isPinned, isTrue);
      expect(restored.isArchived, isFalse);
    });
  });
}
