import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class LanguageToggle extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const LanguageToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.accentDark : AppColors.accent;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: ['english', 'telugu', 'hindi'].map((lang) {
        final isSelected = selected == lang;
        final label = lang == 'english' ? 'English' : lang == 'telugu' ? 'Telugu' : 'Hindi';
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: GestureDetector(
            onTap: () => onChanged(lang),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? accent : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? accent : (isDark ? AppColors.dividerDark : AppColors.divider),
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
