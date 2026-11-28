class NoteReminder {
  const NoteReminder({
    required this.id,
    required this.title,
    required this.scheduledAt,
    required this.createdAt,
    this.noteId,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final DateTime scheduledAt;
  final DateTime createdAt;
  final String? noteId;
  final bool isCompleted;

  factory NoteReminder.fromMap(Map<String, Object?> map) => NoteReminder(
        id: map['id']! as String,
        title: map['title']! as String,
        scheduledAt: DateTime.parse(map['scheduled_at']! as String),
        createdAt: DateTime.parse(map['created_at']! as String),
        noteId: map['note_id'] as String?,
        isCompleted: (map['is_completed']! as int) == 1,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'scheduled_at': scheduledAt.toUtc().toIso8601String(),
        'created_at': createdAt.toUtc().toIso8601String(),
        'note_id': noteId,
        'is_completed': isCompleted ? 1 : 0,
      };
}
