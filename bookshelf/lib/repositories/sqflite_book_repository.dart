import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';
import 'book_repository.dart';

class SqfliteBookRepository implements BookRepository {
  static const _table = 'books';
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    return openDatabase(
      p.join(dir.path, 'bookshelf.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE books (
            id      INTEGER PRIMARY KEY AUTOINCREMENT,
            title   TEXT    NOT NULL,
            author  TEXT    NOT NULL,
            year    INTEGER NOT NULL DEFAULT 0,
            pages   INTEGER NOT NULL DEFAULT 0,
            genres  TEXT    NOT NULL DEFAULT '',
            status  TEXT    NOT NULL DEFAULT 'planned',
            rating  REAL,
            cover   TEXT,
            notes   TEXT,
            added   INTEGER NOT NULL
          )
        ''');
        await db.execute('CREATE INDEX idx_books_title ON books (title)');
        await db.execute('CREATE INDEX idx_books_status ON books (status)');
      },
    );
  }

  @override
  Future<List<Book>> findAll({String? query, ReadingStatus? status}) async {
    final db = await _database;
    final where = <String>[];
    final args = <Object?>[];
    if (query != null && query.trim().isNotEmpty) {
      where.add('(title LIKE ? OR author LIKE ?)');
      args.add('%$query%');
      args.add('%$query%');
    }
    if (status != null) {
      where.add('status = ?');
      args.add(status.name);
    }
    final rows = await db.query(
      _table,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'title COLLATE NOCASE',
    );
    return rows.map(Book.fromMap).toList();
  }

  @override
  Future<Book?> findByID(int id) async {
    final db = await _database;
    final rows = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Book.fromMap(rows.first);
  }

  @override
  Future<Book> insert(Book book) async {
    final db = await _database;
    final id = await db.insert(_table, book.toMap());
    return book.copyWith(id: id);
  }

  @override
  Future<void> update(Book book) async {
    final db = await _database;
    await db.update(
      _table,
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  @override
  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<int> count() async {
    final db = await _database;
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM $_table');
    return (result.first['c'] as int?) ?? 0;
  }

  @override
  Future<Map<ReadingStatus, int>> statistics() async {
    final db = await _database;
    final rows = await db.rawQuery(
      'SELECT status, COUNT(*) AS c FROM $_table GROUP BY status',
    );
    final result = <ReadingStatus, int>{
      ReadingStatus.planned: 0,
      ReadingStatus.reading: 0,
      ReadingStatus.finished: 0,
    };
    for (final row in rows) {
      final s = ReadingStatus.values.firstWhere(
        (e) => e.name == row['status'],
        orElse: () => ReadingStatus.planned,
      );
      result[s] = (row['c'] as int?) ?? 0;
    }
    return result;
  }

  @override
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
