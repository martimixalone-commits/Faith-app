import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../../services/bible_service.dart';

class DailyVerseHelper {
  final BibleService _bibleService;

  DailyVerseHelper(this._bibleService);

  Future<Map<String, dynamic>?> getDailyVerse(String language) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final lastDate = prefs.getString('lastVerseDate_$language');

    if (lastDate == today) {
      final savedRef = prefs.getString('dailyVerseRef_$language');
      if (savedRef != null) {
        final parts = savedRef.split('_');
        if (parts.length == 3) {
          final bookNumber = int.tryParse(parts[0]);
          final chapter = int.tryParse(parts[1]);
          final verse = int.tryParse(parts[2]);
          if (bookNumber != null && chapter != null && verse != null) {
            final verses = await _bibleService.getVerses(language, bookNumber, chapter);
            final match = verses.where((v) => (v['verse'] as int) == verse).firstOrNull;
            if (match != null) {
              final books = await _bibleService.getBooks(language);
              final book = books.firstWhere((b) => (b['book_number'] as int) == bookNumber,
                  orElse: () => {'book_name': ''});
              return {
                'book_name': book['book_name'],
                'book_number': bookNumber,
                'chapter': chapter,
                'verse': verse,
                'text': match['text'],
              };
            }
          }
        }
      }
    }

    // Get a new random verse
    final verse = await _bibleService.getRandomVerse(language);
    if (verse != null) {
      await prefs.setString('lastVerseDate_$language', today);
      await prefs.setString(
        'dailyVerseRef_$language',
        '${verse['book_number']}_${verse['chapter']}_${verse['verse']}',
      );
    }
    return verse;
  }
}
