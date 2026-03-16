import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/language_helper.dart';
import '../../providers/theme_provider.dart';
import '../../providers/bible_provider.dart';
import '../../providers/isar_provider.dart';
import '../../services/bible_service.dart';
import '../../services/isar_service.dart';
import '../../models/song_model.dart';
import '../../widgets/loading_skeleton.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  String _langFilter = 'all';
  bool _loading = false;

  List<Map<String, dynamic>> _verseResults = [];
  List<Song> _songResults = [];

  Future<void> _search(String q) async {
    if (q.isEmpty) {
      setState(() { _verseResults = []; _songResults = []; });
      return;
    }
    setState(() => _loading = true);
    final bibleService = BibleService();
    final isarService = ref.read(isarServiceProvider);
    final langs = _langFilter == 'all' ? ['english', 'telugu', 'hindi'] : [_langFilter];

    final List<Map<String, dynamic>> verses = [];
    for (final lang in langs) {
      final results = await bibleService.searchVerses(lang, q);
      verses.addAll(results.map((r) => {...r, 'language': lang}));
    }

    final notes = await isarService.searchNotes(q);

    if (mounted) {
      setState(() {
        _verseResults = verses;
        _songResults = songs;
        _noteResults = notes;
        _loading = false;
      });
    }
  }

  List<Note> _noteResults = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider);
    final accent = isDark ? AppColors.accentDark : AppColors.accent;

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Verses, Songs, Notes',
                prefixIcon: const Icon(Icons.search_rounded),
                suffix: _query.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          _controller.clear();
                          setState(() {
                            _query = '';
                            _verseResults = [];
                            _songResults = [];
                            _noteResults = [];
                          });
                        },
                        child: const Icon(Icons.close, size: 18),
                      )
                    : null,
              ),
              onChanged: (v) {
                setState(() => _query = v);
                _search(v);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['all', 'english', 'telugu', 'hindi'].map((l) {
                  final label = l == 'all' ? 'All' : getLanguageLabel(l);
                  final selected = _langFilter == l;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      selectedColor: accent,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : null,
                        fontSize: 12,
                      ),
                      onSelected: (_) {
                        setState(() => _langFilter = l);
                        _search(_query);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const VerseListSkeleton()
                : _query.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_rounded,
                                size: 56,
                                color: isDark
                                    ? AppColors.textSecDark
                                    : AppColors.textSecLight),
                            const SizedBox(height: 12),
                            const Text('Search for verses, songs, or notes'),
                          ],
                        ),
                      )
                    : _verseResults.isEmpty &&
                            _songResults.isEmpty &&
                            _noteResults.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off_rounded,
                                    size: 48,
                                    color: isDark
                                        ? AppColors.textSecDark
                                        : AppColors.textSecLight),
                                const SizedBox(height: 12),
                                const Text('No results found'),
                              ],
                            ),
                          )
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              if (_verseResults.isNotEmpty) ...[
                                Text('Verses',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: accent)),
                                const SizedBox(height: 8),
                                ..._verseResults.take(10).map((v) => Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        leading: Icon(Icons.book_rounded,
                                            color: accent, size: 20),
                                        title: Text(
                                          v['text'].toString(),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: getFontForLanguage(
                                              v['language'] as String,
                                              fontSize: 13),
                                        ),
                                        subtitle: Text(
                                          '${v['book_name']} ${v['chapter']}:${v['verse']}',
                                          style: TextStyle(
                                              fontSize: 11, color: accent),
                                        ),
                                        onTap: () {
                                          ref
                                              .read(bibleNavProvider.notifier)
                                              .selectBook(
                                                v['book_number'] as int,
                                                v['book_name'] as String,
                                              );
                                          ref
                                              .read(bibleNavProvider.notifier)
                                              .selectChapter(v['chapter'] as int);
                                          // Navigate to Bible tab in AppShell
                                          final shell = context
                                              .findAncestorStateOfType<AppShellState>();
                                          shell?.switchTab(1);
                                        },
                                      ),
                                    )),
                                const SizedBox(height: 16),
                              ],
                              if (_songResults.isNotEmpty) ...[
                                Text('Songs',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: accent)),
                                const SizedBox(height: 8),
                                ..._songResults.map((s) => Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        leading: Icon(Icons.music_note_rounded,
                                            color: accent, size: 20),
                                        title: Text(s.title,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13)),
                                        subtitle: Text(s.language,
                                            style: TextStyle(
                                                fontSize: 11, color: accent)),
                                        onTap: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (_) =>
                                                    SongDetailScreen(song: s))),
                                      ),
                                    )),
                                const SizedBox(height: 16),
                              ],
                              if (_noteResults.isNotEmpty) ...[
                                Text('Notes',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: accent)),
                                const SizedBox(height: 8),
                                ..._noteResults.map((n) => Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        leading: Icon(Icons.note_rounded,
                                            color: accent, size: 20),
                                        title: Text(n.content,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 13)),
                                        subtitle: Text(n.verseReference,
                                            style: TextStyle(
                                                fontSize: 11, color: accent)),
                                      ),
                                    )),
                              ],
                            ],
                          ),
          ),
        ],
      ),
    );
  }
}
