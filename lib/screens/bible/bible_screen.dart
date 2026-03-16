import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/language_helper.dart';
import '../../models/saved_verse_model.dart';
import '../../models/note_model.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/bible_provider.dart';
import '../../providers/isar_provider.dart';
import '../../widgets/language_toggle.dart';
import '../../widgets/loading_skeleton.dart';
import '../../services/bible_service.dart';

class BibleScreen extends ConsumerStatefulWidget {
  const BibleScreen({super.key});

  @override
  ConsumerState<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends ConsumerState<BibleScreen> {
  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final nav = ref.watch(bibleNavProvider);
    final isDark = ref.watch(themeModeProvider);

    if (nav.selectedBook != null && nav.selectedChapter != null) {
      return ChapterViewScreen(
        language: language,
        bookNumber: nav.selectedBook!,
        bookName: nav.selectedBookName ?? '',
        chapter: nav.selectedChapter!,
      );
    }

    return _BookSelectorScreen(language: language, isDark: isDark);
  }
}

class _BookSelectorScreen extends ConsumerWidget {
  final String language;
  final bool isDark;

  const _BookSelectorScreen({required this.language, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(booksProvider(language));
    final accent = isDark ? AppColors.accentDark : AppColors.accent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bible'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: LanguageToggle(
              selected: language,
              onChanged: (lang) => ref.read(languageProvider.notifier).setLanguage(lang),
            ),
          ),
        ],
      ),
      body: booksAsync.when(
        loading: () => const VerseListSkeleton(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (books) => GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: books.length,
          itemBuilder: (_, i) {
            final book = books[i];
            return GestureDetector(
              onTap: () {
                ref.read(bibleNavProvider.notifier).selectBook(
                  book['book_number'] as int,
                  book['book_name'] as String,
                );
              },
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${book['book_number']}',
                        style: TextStyle(
                          fontSize: 10,
                          color: accent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        book['book_name'] as String,
                        style: getFontForLanguage(language,
                            fontSize: 13, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class ChapterViewScreen extends ConsumerStatefulWidget {
  final String language;
  final int bookNumber;
  final String bookName;
  final int chapter;

  const ChapterViewScreen({
    super.key,
    required this.language,
    required this.bookNumber,
    required this.bookName,
    required this.chapter,
  });

  @override
  ConsumerState<ChapterViewScreen> createState() => _ChapterViewScreenState();
}

class _ChapterViewScreenState extends ConsumerState<ChapterViewScreen> {
  int? _selectedVerse;
  bool _showActionBar = false;

  void _selectVerse(int verse) {
    setState(() {
      if (_selectedVerse == verse) {
        _selectedVerse = null;
        _showActionBar = false;
      } else {
        _selectedVerse = verse;
        _showActionBar = true;
      }
    });
  }

  Future<void> _saveVerse(Map<String, dynamic> verseData) async {
    final ref2 = '${widget.bookName} ${widget.chapter}:${verseData['verse']}';
    final saved = SavedVerse()
      ..reference = ref2
      ..text = verseData['text'].toString()
      ..language = widget.language
      ..savedAt = DateTime.now();
    await ref.read(isarServiceProvider).saveVerse(saved);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verse saved ✝'), duration: Duration(seconds: 2)),
      );
      setState(() { _selectedVerse = null; _showActionBar = false; });
    }
  }

  Future<void> _addNote(Map<String, dynamic> verseData) async {
    final ref2 = '${widget.bookName} ${widget.chapter}:${verseData['verse']}';
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Note for $ref2'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Write your note...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await ref.read(isarServiceProvider).saveNote(
                  Note()
                    ..verseReference = ref2
                    ..content = controller.text
                    ..createdAt = DateTime.now(),
                );
              }
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider);
    final accent = isDark ? AppColors.accentDark : AppColors.accent;
    final chaptersAsync = ref.watch(chaptersProvider((language: widget.language, bookNumber: widget.bookNumber)));
    final versesAsync = ref.watch(versesProvider((language: widget.language, bookNumber: widget.bookNumber, chapter: widget.chapter)));

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            ref.read(bibleNavProvider.notifier).state = const BibleNavigationState();
          },
        ),
        title: Text('${widget.bookName} ${widget.chapter}'),
        actions: [
          chaptersAsync.when(
            data: (chapters) => DropdownButton<int>(
              value: widget.chapter,
              underline: const SizedBox(),
              icon: Icon(Icons.arrow_drop_down, color: accent),
              items: chapters.map((c) => DropdownMenuItem(
                value: c,
                child: Text('Chapter $c', style: const TextStyle(fontSize: 13)),
              )).toList(),
              onChanged: (c) {
                if (c != null) ref.read(bibleNavProvider.notifier).selectChapter(c);
              },
            ),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          versesAsync.when(
            loading: () => const VerseListSkeleton(),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (verses) => GestureDetector(
              onTap: () => setState(() { _selectedVerse = null; _showActionBar = false; }),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: verses.length,
                itemBuilder: (_, i) {
                  final v = verses[i];
                  final verseNum = v['verse'] as int;
                  final isSelected = _selectedVerse == verseNum;
                  return GestureDetector(
                    onTap: () => _selectVerse(verseNum),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? accent.withOpacity(0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '$verseNum',
                              style: TextStyle(
                                color: accent,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              v['text'].toString(),
                              style: getFontForLanguage(
                                widget.language,
                                fontSize: 15,
                                color: isDark ? AppColors.textPrimDark : AppColors.textPrimLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Slide-up action bar
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            bottom: _showActionBar ? 0 : -80,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : AppColors.cardLight,
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12)],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(Icons.bookmark_border_rounded, color: accent),
                    onPressed: () {
                      final verses = versesAsync.valueOrNull;
                      if (verses == null) return;
                      final vData = verses.firstWhere(
                        (v) => (v['verse'] as int) == _selectedVerse,
                        orElse: () => {},
                      );
                      if (vData.isNotEmpty) _saveVerse(vData);
                    },
                    tooltip: 'Save',
                  ),
                  IconButton(
                    icon: Icon(Icons.share_rounded, color: accent),
                    onPressed: () {
                      final verses = versesAsync.valueOrNull;
                      if (verses == null) return;
                      final vData = verses.firstWhere(
                        (v) => (v['verse'] as int) == _selectedVerse,
                        orElse: () => {},
                      );
                      if (vData.isNotEmpty) {
                        Share.share('"${vData['text']}"\n— ${widget.bookName} ${widget.chapter}:${vData['verse']}');
                      }
                    },
                    tooltip: 'Share',
                  ),
                  IconButton(
                    icon: Icon(Icons.copy_rounded, color: accent),
                    onPressed: () {
                      final verses = versesAsync.valueOrNull;
                      if (verses == null) return;
                      final vData = verses.firstWhere(
                        (v) => (v['verse'] as int) == _selectedVerse,
                        orElse: () => {},
                      );
                      if (vData.isNotEmpty) {
                        Clipboard.setData(ClipboardData(
                          text: '"${vData['text']}"\n— ${widget.bookName} ${widget.chapter}:${vData['verse']}',
                        ));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Copied to clipboard'), duration: Duration(seconds: 1)),
                        );
                      }
                    },
                    tooltip: 'Copy',
                  ),
                  IconButton(
                    icon: Icon(Icons.note_add_rounded, color: accent),
                    onPressed: () {
                      final verses = versesAsync.valueOrNull;
                      if (verses == null) return;
                      final vData = verses.firstWhere(
                        (v) => (v['verse'] as int) == _selectedVerse,
                        orElse: () => {},
                      );
                      if (vData.isNotEmpty) _addNote(vData);
                    },
                    tooltip: 'Note',
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded,
                        color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
                    onPressed: () => setState(() { _selectedVerse = null; _showActionBar = false; }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        onPressed: () {
          final chapters = chaptersAsync.valueOrNull;
          if (chapters == null) return;
          final idx = chapters.indexOf(widget.chapter);
          if (idx < chapters.length - 1) {
            ref.read(bibleNavProvider.notifier).selectChapter(chapters[idx + 1]);
          }
        },
        child: const Icon(Icons.arrow_forward_rounded),
      ),
    );
  }
}
