import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/theme_provider.dart';
import '../ai_assistant/ai_chat_screen.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  static const List<Map<String, dynamic>> _categories = [
    {'icon': '😊', 'label': 'Happy', 'prompt': 'Give 5 Bible verses about joy and happiness with references'},
    {'icon': '😢', 'label': 'Sad', 'prompt': 'Give 5 Bible verses for comfort when feeling sad'},
    {'icon': '✝️', 'label': 'Faith', 'prompt': 'Give 5 Bible verses about faith and trust in God'},
    {'icon': '💪', 'label': 'Encouragement', 'prompt': 'Give 5 encouraging Bible verses with references'},
    {'icon': '🌿', 'label': 'Healing', 'prompt': 'Give 5 Bible verses about healing and restoration'},
    {'icon': '🛡️', 'label': 'Strength', 'prompt': 'Give 5 Bible verses about strength and courage'},
    {'icon': '❤️', 'label': 'Love', 'prompt': 'Give 5 Bible verses about God\'s love'},
    {'icon': '🙏', 'label': 'Prayer', 'prompt': 'Give 5 Bible verses about prayer'},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider);
    final accent = isDark ? AppColors.accentDark : AppColors.accent;

    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _categories.length,
        itemBuilder: (_, i) {
          final cat = _categories[i];
          return GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => AiChatScreen(initialMessage: cat['prompt'] as String),
              ));
            },
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(cat['icon'] as String, style: const TextStyle(fontSize: 32)),
                  const SizedBox(height: 8),
                  Text(
                    cat['label'] as String,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isDark ? AppColors.textPrimDark : AppColors.textPrimLight,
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
}
