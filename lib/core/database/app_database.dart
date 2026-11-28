import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../features/notes/domain/models/note.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final root = await getDatabasesPath();
    _database = await openDatabase(
      p.join(root, 'nottia.db'),
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            is_pinned INTEGER NOT NULL DEFAULT 0,
            is_archived INTEGER NOT NULL DEFAULT 0,
            deleted_at TEXT,
            drawing_data TEXT
          )
        ''');
        await db.execute(
          'CREATE INDEX notes_updated_at_idx ON notes(updated_at)',
        );
        await db.execute(
          'CREATE INDEX notes_deleted_at_idx ON notes(deleted_at)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE notes ADD COLUMN deleted_at TEXT');
          await db.execute(
            'CREATE INDEX notes_deleted_at_idx ON notes(deleted_at)',
          );
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE notes ADD COLUMN drawing_data TEXT');
        }
      },
    );
    await purgeExpiredTrash();
    return _database!;
  }

  Future<List<Note>> getNotes({String query = ''}) async {
    final db = await database;
    final normalized = query.trim();
    final rows = await db.query(
      'notes',
      where: normalized.isEmpty
          ? 'is_archived = 0 AND deleted_at IS NULL'
          : 'is_archived = 0 AND deleted_at IS NULL AND (title LIKE ? OR content LIKE ?)',
      whereArgs: normalized.isEmpty
          ? null
          : ['%$normalized%', '%$normalized%'],
      orderBy: 'is_pinned DESC, updated_at DESC',
    );
    return rows.map(Note.fromMap).toList(growable: false);
  }

  Future<List<Note>> getTrash() async {
    final db = await database;
    final cutoff = DateTime.now().toUtc().subtract(const Duration(days: 30)).toIso8601String();
    await db.delete('notes', where: 'deleted_at IS NOT NULL AND deleted_at <= ?', whereArgs: [cutoff]);
    final rows = await db.query(
      'notes',
      where: 'deleted_at IS NOT NULL',
      orderBy: 'deleted_at DESC',
    );
    return rows.map(Note.fromMap).toList(growable: false);
  }

  Future<void> saveNote(Note note) async {
    final db = await database;
    await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> moveToTrash(String id) async {
    final db = await database;
    await db.update(
      'notes',
      {'deleted_at': DateTime.now().toUtc().toIso8601String()},
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
    );
  }

  Future<void> restoreNote(String id) async {
    final db = await database;
    await purgeExpiredTrash();
    await db.update(
      'notes',
      {'deleted_at': null, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deletePermanently(String id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> emptyTrash() async {
    final db = await database;
    await db.delete('notes', where: 'deleted_at IS NOT NULL');
  }

  Future<void> purgeExpiredTrash() async {
    final db = _database;
    if (db == null) return;
    final cutoff = DateTime.now()
        .toUtc()
        .subtract(const Duration(days: 30))
        .toIso8601String();
    await db.delete(
      'notes',
      where: 'deleted_at IS NOT NULL AND deleted_at <= ?',
      whereArgs: [cutoff],
    );
  }

  Future<void> setPinned(String id, bool pinned) async {
    final db = await database;
    await db.update(
      'notes',
      {
        'is_pinned': pinned ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
