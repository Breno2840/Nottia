class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.isPinned = false,
    this.isArchived = false,
    this.deletedAt,
    this.drawingData,
  });

  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPinned;
  final bool isArchived;
  final DateTime? deletedAt;
  final String? drawingData;

  factory Note.fromMap(Map<String, Object?> map) => Note(
        id: map['id']! as String,
        title: map['title']! as String,
        content: map['content']! as String,
        createdAt: DateTime.parse(map['created_at']! as String),
        updatedAt: DateTime.parse(map['updated_at']! as String),
        isPinned: (map['is_pinned']! as int) == 1,
        isArchived: (map['is_archived']! as int) == 1,
        deletedAt: map['deleted_at'] == null
            ? null
            : DateTime.parse(map['deleted_at']! as String),
        drawingData: map['drawing_data'] as String?,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'content': content,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_pinned': isPinned ? 1 : 0,
        'is_archived': isArchived ? 1 : 0,
        'deleted_at': deletedAt?.toUtc().toIso8601String(),
        'drawing_data': drawingData,
      };
}
