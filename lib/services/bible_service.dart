import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class BibleService {
  static Database? _db;

  Future<Database> get db async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'faith_companion.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS bible_verses (
            id          INTEGER PRIMARY KEY AUTOINCREMENT,
            language    TEXT NOT NULL,
            book_number INTEGER NOT NULL,
            book_name   TEXT NOT NULL,
            chapter     INTEGER NOT NULL,
            verse       INTEGER NOT NULL,
            text        TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_lookup 
            ON bible_verses(language, book_number, chapter, verse)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_search 
            ON bible_verses(language, text)
        ''');

        await _importLanguage(db, 'english', 'assets/bibles/english.json');
        await _importLanguage(db, 'telugu', 'assets/bibles/telugu.json');
        await _importLanguage(db, 'hindi', 'assets/bibles/hindi.json');
      },
    );
  }

  Future<void> _importLanguage(Database db, String lang, String assetPath) async {
    final jsonStr = await rootBundle.loadString(assetPath);
    final Map<String, dynamic> data = jsonDecode(jsonStr);
    final bookNames = await _loadBookNames(lang);

    final batch = db.batch();
    data.forEach((bookNum, chapters) {
      final bookIndex = int.parse(bookNum) - 1;
      if (bookIndex < 0 || bookIndex >= bookNames.length) return;
      final bookName = bookNames[bookIndex];
      (chapters as Map).forEach((chapterNum, verses) {
        (verses as Map).forEach((verseNum, text) {
          batch.insert('bible_verses', {
            'language': lang,
            'book_number': int.parse(bookNum),
            'book_name': bookName,
            'chapter': int.parse(chapterNum),
            'verse': int.parse(verseNum),
            'text': text.toString(),
          });
        });
      });
    });
    await batch.commit(noResult: true);
  }

  Future<List<String>> _loadBookNames(String language) async {
    final jsonStr = await rootBundle.loadString('assets/bibles/book_names.json');
    final Map<String, dynamic> data = jsonDecode(jsonStr);
    final List<dynamic> names = data[language] ?? [];
    return names.cast<String>();
  }

  Future<List<Map<String, dynamic>>> getBooks(String language) async {
    final database = await db;
    final result = await database.rawQuery(
      'SELECT DISTINCT book_number, book_name FROM bible_verses WHERE language = ? ORDER BY book_number',
      [language],
    );
    return result.cast<Map<String, dynamic>>();
  }

  Future<List<int>> getChapters(String language, int bookNumber) async {
    final database = await db;
    final result = await database.rawQuery(
      'SELECT DISTINCT chapter FROM bible_verses WHERE language = ? AND book_number = ? ORDER BY chapter',
      [language, bookNumber],
    );
    return result.map((r) => r['chapter'] as int).toList();
  }

  Future<List<Map<String, dynamic>>> getVerses(String language, int bookNumber, int chapter) async {
    final database = await db;
    final result = await database.rawQuery(
      'SELECT verse, text FROM bible_verses WHERE language = ? AND book_number = ? AND chapter = ? ORDER BY verse',
      [language, bookNumber, chapter],
    );
    return result.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> searchVerses(String language, String query) async {
    final database = await db;
    final result = await database.rawQuery(
      'SELECT book_name, book_number, chapter, verse, text FROM bible_verses WHERE language = ? AND text LIKE ? LIMIT 50',
      [language, '%$query%'],
    );
    return result.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>?> getRandomVerse(String language) async {
    final database = await db;
    final result = await database.rawQuery(
      'SELECT book_name, book_number, chapter, verse, text FROM bible_verses WHERE language = ? ORDER BY RANDOM() LIMIT 1',
      [language],
    );
    return result.isNotEmpty ? result.first.cast<String, dynamic>() : null;
  }

  Future<bool> isDatabaseInitialized() async {
    try {
      final database = await db;
      final result = await database.rawQuery(
        'SELECT COUNT(*) as count FROM bible_verses WHERE language = ?',
        ['english'],
      );
      final count = result.first['count'] as int? ?? 0;
      return count > 0;
    } catch (e) {
      return false;
    }
  }
}
