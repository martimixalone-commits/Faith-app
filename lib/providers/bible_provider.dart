import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/bible_service.dart';

final bibleServiceProvider = Provider<BibleService>((ref) => BibleService());

final booksProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, language) async {
  final service = ref.read(bibleServiceProvider);
  return service.getBooks(language);
});

final chaptersProvider = FutureProvider.family<List<int>, ({String language, int bookNumber})>((ref, args) async {
  final service = ref.read(bibleServiceProvider);
  return service.getChapters(args.language, args.bookNumber);
});

final versesProvider = FutureProvider.family<List<Map<String, dynamic>>, ({String language, int bookNumber, int chapter})>((ref, args) async {
  final service = ref.read(bibleServiceProvider);
  return service.getVerses(args.language, args.bookNumber, args.chapter);
});

final searchVersesProvider = FutureProvider.family<List<Map<String, dynamic>>, ({String language, String query})>((ref, args) async {
  if (args.query.isEmpty) return [];
  final service = ref.read(bibleServiceProvider);
  return service.searchVerses(args.language, args.query);
});

// Selected book and chapter state
class BibleNavigationState {
  final int? selectedBook;
  final String? selectedBookName;
  final int? selectedChapter;

  const BibleNavigationState({
    this.selectedBook,
    this.selectedBookName,
    this.selectedChapter,
  });

  BibleNavigationState copyWith({
    int? selectedBook,
    String? selectedBookName,
    int? selectedChapter,
  }) {
    return BibleNavigationState(
      selectedBook: selectedBook ?? this.selectedBook,
      selectedBookName: selectedBookName ?? this.selectedBookName,
      selectedChapter: selectedChapter ?? this.selectedChapter,
    );
  }
}

final bibleNavProvider = StateNotifierProvider<BibleNavNotifier, BibleNavigationState>((ref) {
  return BibleNavNotifier();
});

class BibleNavNotifier extends StateNotifier<BibleNavigationState> {
  BibleNavNotifier() : super(const BibleNavigationState());

  void selectBook(int bookNumber, String bookName) {
    state = state.copyWith(selectedBook: bookNumber, selectedBookName: bookName, selectedChapter: 1);
  }

  void selectChapter(int chapter) {
    state = state.copyWith(selectedChapter: chapter);
  }
}
