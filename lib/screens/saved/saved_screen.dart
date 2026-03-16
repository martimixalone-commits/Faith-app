import 'package:intl/intl.dart';
import '../../models/note_model.dart';

class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  List<SavedVerse>? _verses;
  List<Note>? _notes;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final isar = ref.read(isarServiceProvider);
    final verses = await isar.getSavedVerses();
    final notes = await isar.getNotes();
    if (mounted) {
      setState(() {
        _verses = verses;
        _notes = notes;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider);
    final accent = isDark ? AppColors.accentDark : AppColors.accent;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Collection'),
          bottom: TabBar(
            indicatorColor: accent,
            labelColor: accent,
            unselectedLabelColor: isDark ? AppColors.textSecDark : AppColors.textSecLight,
            tabs: const [
              Tab(text: 'Verses', icon: Icon(Icons.bookmark_rounded)),
              Tab(text: 'Notes', icon: Icon(Icons.note_rounded)),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildVerseList(isDark, accent),
                  _buildNoteList(isDark, accent),
                ],
              ),
      ),
    );
  }

  Widget _buildVerseList(bool isDark, Color accent) {
    if (_verses == null || _verses!.isEmpty) {
      return _buildEmptyState(
        isDark,
        Icons.bookmark_border_rounded,
        'No saved verses yet',
        'Tap a verse in Bible to save it',
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _verses!.length,
        itemBuilder: (_, i) {
          final v = _verses![i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          v.reference,
                          style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      _buildActions(
                        onShare: () => Share.share('"${v.text}"\n— ${v.reference}'),
                        onDelete: () async {
                          await ref.read(isarServiceProvider).deleteSavedVerse(v.id);
                          _load();
                        },
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '"${v.text}"',
                    style: getFontForLanguage(v.language, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(getLanguageLabel(v.language), style: const TextStyle(fontSize: 11)),
                    backgroundColor: accent.withOpacity(0.1),
                    side: BorderSide(color: accent.withOpacity(0.3)),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoteList(bool isDark, Color accent) {
    if (_notes == null || _notes!.isEmpty) {
      return _buildEmptyState(
        isDark,
        Icons.note_alt_outlined,
        'No notes yet',
        'Add notes to verses for deep reflection',
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _notes!.length,
        itemBuilder: (_, i) {
          final n = _notes![i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          n.verseReference,
                          style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      _buildActions(
                        onShare: () => Share.share('Note on ${n.verseReference}:\n\n${n.content}'),
                        onDelete: () async {
                          await ref.read(isarServiceProvider).deleteNote(n.id);
                          _load();
                        },
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    n.content,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat('MMM dd, yyyy • hh:mm a').format(n.createdAt),
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, IconData icon, String title, String sub) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 56, color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
          const SizedBox(height: 12),
          Text(title),
          const SizedBox(height: 4),
          Text(
            sub,
            style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
          ),
        ],
      ),
    );
  }

  Widget _buildActions({required VoidCallback onShare, required VoidCallback onDelete, required bool isDark}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onShare,
          child: Icon(Icons.share_rounded, size: 18, color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onDelete,
          child: Icon(Icons.delete_outline_rounded, size: 18, color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
        ),
      ],
    );
  }
}
