import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'providers/theme_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/bible/bible_screen.dart';
import 'screens/songs/song_library_screen.dart';
import 'screens/search/search_screen.dart';
import 'screens/ai_assistant/ai_chat_screen.dart';
import 'screens/categories/categories_screen.dart';
import 'screens/saved/saved_screen.dart';

import 'widgets/bottom_nav_bar.dart';

class FaithCompanionApp extends ConsumerWidget {
  const FaithCompanionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Faith Companion',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/home': (_) => const AppShell(),
        '/saved': (_) => const SavedScreen(),
        '/categories': (_) => const CategoriesScreen(),
        '/ai': (_) => const AiChatScreen(),
      },
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void switchTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    const screens = [
      _HomeTabWrapper(),
      BibleScreen(),
      SongLibraryScreen(),
      SearchScreen(),
      AiChatScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class _HomeTabWrapper extends StatelessWidget {
  const _HomeTabWrapper();

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      onTabSwitch: (i) {
        final shell = context.findAncestorStateOfType<AppShellState>();
        shell?.switchTab(i);
      },
    );
  }
}
