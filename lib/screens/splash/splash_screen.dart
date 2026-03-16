import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../services/bible_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  double _progress = 0.0;
  String _statusText = 'Preparing...';
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final prefs = await SharedPreferences.getInstance();
    final initialized = prefs.getBool('db_initialized') ?? false;

    if (initialized) {
      await Future.delayed(const Duration(milliseconds: 1000));
      if (mounted) _navigateToHome();
      return;
    }

    setState(() {
      _statusText = 'Setting up your Bible...';
      _progress = 0.05;
    });

    final bibleService = BibleService();

    try {
      // Import triggers onCreate which imports all 3 languages
      // We show progress by updating status
      setState(() { _statusText = 'Loading English Bible...'; _progress = 0.1; });
      // Initialize DB (will import all 3 languages on first launch)
      await bibleService.db;

      setState(() { _statusText = 'All done! ✝'; _progress = 1.0; });

      await prefs.setBool('db_initialized', true);
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) _navigateToHome();
    } catch (e) {
      setState(() { _statusText = 'Error: $e'; });
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacementNamed('/home');
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.accentDark : AppColors.accent;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.menu_book_rounded, size: 80, color: accent),
                const SizedBox(height: 20),
                Text(
                  'Faith Companion',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textPrimDark : AppColors.textPrimLight,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your AI-powered Bible companion',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                  ),
                ),
                const SizedBox(height: 48),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: isDark ? AppColors.dividerDark : AppColors.divider,
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    _statusText,
                    key: ValueKey(_statusText),
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
