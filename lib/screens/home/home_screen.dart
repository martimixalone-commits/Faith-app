import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/daily_verse_helper.dart';
import '../../core/utils/language_helper.dart';
import '../../models/saved_verse_model.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/isar_provider.dart';
import '../../services/bible_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final ValueChanged<int>? onTabSwitch;

  const HomeScreen({super.key, this.onTabSwitch});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Map<String, dynamic>? _dailyVerse;
  bool _loadingVerse = true;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final List<String> _langs = ['english', 'telugu', 'hindi'];
  final Map<String, Map<String, dynamic>?> _verses = {};

  @override
  void initState() {
    super.initState();
    _loadVerses();
  }

  Future<void> _loadVerses() async {
    final service = BibleService();
    final helper = DailyVerseHelper(service);
    for (final lang in _langs) {
      _verses[lang] = await helper.getDailyVerse(lang);
    }
    if (mounted) {
      setState(() {
        _dailyVerse = _verses['english'];
        _loadingVerse = false;
      });
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
      _dailyVerse = _verses[_langs[index]];
    });
    ref.read(languageProvider.notifier).setLanguage(_langs[index]);
  }

  Future<void> _saveCurrentVerse() async {
    final verse = _verses[_langs[_currentPage]];
    if (verse == null) return;
    final lang = _langs[_currentPage];
    final ref2 = '${verse['book_name']} ${verse['chapter']}:${verse['verse']}';
    final saved = SavedVerse()
      ..reference = ref2
      ..text = verse['text'].toString()
      ..language = lang
      ..savedAt = DateTime.now();
    await ref.read(isarServiceProvider).saveVerse(saved);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verse saved! ✝'), duration: Duration(seconds: 2)),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider);
    final accent = isDark ? AppColors.accentDark : AppColors.accent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Faith Companion'),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: accent),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(Icons.add, color: accent, size: 22),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDailyVerseCard(context, isDark, accent),
            const SizedBox(height: 24),
            Text(
              'Quick Access',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textPrimDark : AppColors.textPrimLight,
              ),
            ),
            const SizedBox(height: 12),
            _buildQuickAccessGrid(context, accent),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyVerseCard(BuildContext context, bool isDark, Color accent) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Daily Verse',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: accent,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, size: 18,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight),
                  onSelected: (val) {
                    if (val == 'save') _saveCurrentVerse();
                    if (val == 'share') {
                      final v = _verses[_langs[_currentPage]];
                      if (v != null) {
                        Share.share('${v['text']}\n— ${v['book_name']} ${v['chapter']}:${v['verse']}');
                      }
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'save', child: Text('Save')),
                    PopupMenuItem(value: 'share', child: Text('Share')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 130,
              child: _loadingVerse
                  ? const Center(child: CircularProgressIndicator())
                  : PageView.builder(
                      controller: _pageController,
                      onPageChanged: _onPageChanged,
                      itemCount: 3,
                      itemBuilder: (_, index) {
                        final v = _verses[_langs[index]];
                        if (v == null) return const SizedBox();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                '"${v['text']}"',
                                style: getFontForLanguage(
                                  _langs[index],
                                  fontSize: 15,
                                  color: isDark ? AppColors.textPrimDark : AppColors.textPrimLight,
                                ),
                                maxLines: 5,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${v['book_name']} ${v['chapter']}:${v['verse']}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: accent,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Row(
                  children: List.generate(3, (i) => Container(
                    margin: const EdgeInsets.only(right: 4),
                    width: i == _currentPage ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _currentPage ? accent : (isDark ? AppColors.dividerDark : AppColors.divider),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  )),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _saveCurrentVerse,
                  icon: Icon(Icons.bookmark_border_rounded, size: 18, color: accent),
                  label: Text('Save', style: TextStyle(color: accent, fontSize: 13)),
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                ),
                TextButton.icon(
                  onPressed: () {
                    final v = _verses[_langs[_currentPage]];
                    if (v != null) {
                      Share.share('"${v['text']}"\n— ${v['book_name']} ${v['chapter']}:${v['verse']}');
                    }
                  },
                  icon: Icon(Icons.share_rounded, size: 18, color: accent),
                  label: Text('Share', style: TextStyle(color: accent, fontSize: 13)),
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessGrid(BuildContext context, Color accent) {
    final items = [
      {'icon': Icons.menu_book_rounded, 'label': 'Bible', 'tab': 1},
      {'icon': Icons.music_note_rounded, 'label': 'Songs', 'tab': 2},
      {'icon': Icons.bookmark_rounded, 'label': 'Saved', 'route': '/saved'},
      {'icon': Icons.auto_awesome_rounded, 'label': 'AI Assistant', 'tab': 4},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return GestureDetector(
          onTap: () {
            if (item.containsKey('tab')) {
              if (widget.onTabSwitch != null) {
                widget.onTabSwitch!(item['tab'] as int);
              }
            } else if (item.containsKey('route')) {
              Navigator.pushNamed(context, item['route'] as String);
            }
          },
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item['icon'] as IconData, color: accent, size: 28),
                const SizedBox(height: 8),
                Text(
                  item['label'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
