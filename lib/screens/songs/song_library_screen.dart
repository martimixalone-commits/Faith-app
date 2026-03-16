import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/language_helper.dart';
import '../../models/song_model.dart';
import '../../providers/theme_provider.dart';
import '../../providers/isar_provider.dart';

class SongLibraryScreen extends ConsumerStatefulWidget {
  const SongLibraryScreen({super.key});

  @override
  ConsumerState<SongLibraryScreen> createState() => _SongLibraryScreenState();
}

class _SongLibraryScreenState extends ConsumerState<SongLibraryScreen> {
  String _filterLang = 'all';
  final _searchController = TextEditingController();
  String _searchQuery = '';
  List<Song>? _songs;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  Future<void> _loadSongs() async {
    setState(() => _loading = true);
    final service = ref.read(isarServiceProvider);
    final songs = await service.getSongs(language: _filterLang == 'all' ? null : _filterLang);
    if (mounted) setState(() { _songs = songs; _loading = false; });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider);
    final accent = isDark ? AppColors.accentDark : AppColors.accent;

    List<Song>? displayed = _songs;
    if (_searchQuery.isNotEmpty && displayed != null) {
      displayed = displayed.where((s) => s.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Song Library'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (val) {
              setState(() => _filterLang = val);
              _loadSongs();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'all', child: Text('All Languages')),
              PopupMenuItem(value: 'English', child: Text('English')),
              PopupMenuItem(value: 'Telugu', child: Text('Telugu')),
              PopupMenuItem(value: 'Hindi', child: Text('Hindi')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search songs...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : displayed == null || displayed.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.music_off_rounded, size: 48,
                                color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
                            const SizedBox(height: 12),
                            const Text('No songs yet. Add your first song!'),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadSongs,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: displayed.length,
                          itemBuilder: (_, i) {
                            final song = displayed![i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: accent.withOpacity(0.2),
                                  child: Icon(Icons.music_note_rounded, color: accent),
                                ),
                                title: Text(song.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text(song.language, style: TextStyle(fontSize: 12, color: accent)),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () => Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => SongDetailScreen(song: song))),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddSongScreen()));
          _loadSongs();
        },
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class SongDetailScreen extends ConsumerWidget {
  final Song song;

  const SongDetailScreen({super.key, required this.song});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider);
    final accent = isDark ? AppColors.accentDark : AppColors.accent;

    return Scaffold(
      appBar: AppBar(
        title: Text(song.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () async {
              await Navigator.push(context,
                MaterialPageRoute(builder: (_) => AddSongScreen(song: song)));
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              Share.share('Song: ${song.title}\n\n${song.lyrics}');
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete Song'),
                  content: const Text('Are you sure?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                  ],
                ),
              );
              if (confirm == true) {
                await ref.read(isarServiceProvider).deleteSong(song.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Chip(
              label: Text(song.language, style: TextStyle(color: accent, fontSize: 12)),
              backgroundColor: accent.withOpacity(0.1),
              side: BorderSide(color: accent.withOpacity(0.3)),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                song.lyrics,
                style: getFontForLanguage(
                  song.language.toLowerCase(),
                  fontSize: 15,
                  color: isDark ? AppColors.textPrimDark : AppColors.textPrimLight,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AddSongScreen extends ConsumerStatefulWidget {
  final Song? song;

  const AddSongScreen({super.key, this.song});

  @override
  ConsumerState<AddSongScreen> createState() => _AddSongScreenState();
}

class _AddSongScreenState extends ConsumerState<AddSongScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _titleController = TextEditingController();
  final _lyricsController = TextEditingController();
  String _selectedLanguage = 'English';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    if (widget.song != null) {
      _titleController.text = widget.song!.title;
      _lyricsController.text = widget.song!.lyrics;
      _selectedLanguage = widget.song!.language;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _lyricsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleController.text.isNotEmpty && _lyricsController.text.isNotEmpty) {
      setState(() => _saving = true);
      final song = widget.song ?? Song();
      song.title = _titleController.text.trim();
      song.lyrics = _lyricsController.text.trim();
      song.language = _selectedLanguage;
      song.source = _tabController.index == 0 ? 'pasted' : 'manual';
      song.createdAt = DateTime.now();
      await ref.read(isarServiceProvider).saveSong(song);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider);
    final accent = isDark ? AppColors.accentDark : AppColors.accent;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.song != null ? 'Edit Song' : 'Add Song'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: accent,
          indicatorColor: accent,
          tabs: const [Tab(text: 'Paste Lyrics'), Tab(text: 'Create New')],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Song Title *', prefixIcon: Icon(Icons.title_rounded)),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedLanguage,
              decoration: const InputDecoration(labelText: 'Language'),
              items: ['English', 'Telugu', 'Hindi']
                  .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedLanguage = v!),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _lyricsController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  labelText: 'Lyrics *',
                  alignLabelWithHint: true,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Song'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
