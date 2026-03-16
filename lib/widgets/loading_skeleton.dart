import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../core/theme/app_colors.dart';

class LoadingSkeleton extends StatelessWidget {
  final double height;
  final double? width;
  final double borderRadius;

  const LoadingSkeleton({
    super.key,
    this.height = 20,
    this.width,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE8E0D5),
      highlightColor: isDark ? const Color(0xFF4A4A4A) : const Color(0xFFF5F0EA),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class VerseListSkeleton extends StatelessWidget {
  const VerseListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LoadingSkeleton(height: 12, width: 30),
            const SizedBox(height: 8),
            LoadingSkeleton(height: 16, width: MediaQuery.of(context).size.width * 0.9),
            const SizedBox(height: 4),
            LoadingSkeleton(height: 16, width: MediaQuery.of(context).size.width * 0.7),
          ],
        ),
      ),
    );
  }
}
