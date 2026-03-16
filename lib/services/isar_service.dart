import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/saved_verse_model.dart';
import '../models/song_model.dart';
import '../models/note_model.dart';

class IsarService {
  static Isar? _isar;

  Future<Isar> get isar async {
    _isar ??= await _initIsar();
    return _isar!;
  }

  Future<Isar> _initIsar() async {
    final dir = await getApplicationDocumentsDirectory();
    return await Isar.open(
      [SavedVerseSchema, SongSchema, NoteSchema],
      directory: dir.path,
    );
  }

  // SAVED VERSES
  Future<List<SavedVerse>> getSavedVerses() async {
    final db = await isar;
    return db.savedVerses.where().sortBySavedAtDesc().findAll();
  }

  Future<void> saveVerse(SavedVerse verse) async {
    final db = await isar;
    await db.writeTxn(() async => db.savedVerses.put(verse));
  }

  Future<void> deleteSavedVerse(int id) async {
    final db = await isar;
    await db.writeTxn(() async => db.savedVerses.delete(id));
  }

  Future<bool> isVerseSaved(String reference) async {
    final db = await isar;
    final count = await db.savedVerses.filter().referenceEqualTo(reference).count();
    return count > 0;
  }

  // SONGS
  Future<List<Song>> getSongs({String? language}) async {
    final db = await isar;
    if (language != null && language != 'all') {
      return db.songs.filter().languageEqualTo(language).sortByTitle().findAll();
    }
    return db.songs.where().sortByTitle().findAll();
  }

  Future<List<Song>> searchSongs(String query) async {
    final db = await isar;
    return db.songs.filter().titleContains(query, caseSensitive: false).findAll();
  }

  Future<void> saveSong(Song song) async {
    final db = await isar;
    await db.writeTxn(() async => db.songs.put(song));
  }

  Future<void> deleteSong(int id) async {
    final db = await isar;
    await db.writeTxn(() async => db.songs.delete(id));
  }

  // NOTES
  Future<List<Note>> getNotes() async {
    final db = await isar;
    return db.notes.where().sortByCreatedAtDesc().findAll();
  }

  Future<List<Note>> searchNotes(String query) async {
    final db = await isar;
    return db.notes.filter().contentContains(query, caseSensitive: false).findAll();
  }

  Future<void> saveNote(Note note) async {
    final db = await isar;
    await db.writeTxn(() async => db.notes.put(note));
  }

  Future<void> deleteNote(int id) async {
    final db = await isar;
    await db.writeTxn(() async => db.notes.delete(id));
  }
}
