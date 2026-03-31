import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme.dart';
import 'app_surface_widgets.dart';

class FilterChipRow extends StatelessWidget {
  final List<String> items;
  final String selected;
  final ValueChanged<String> onSelect;

  const FilterChipRow({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final isActive = items[i] == selected;

          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onSelect(items[i]);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primary
                    : (isDark ? AppColors.darkCardAlt : AppColors.lightCardAlt),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: isActive
                      ? AppColors.primary
                      : (isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder),
                ),
              ),
              child: Center(
                child: Text(
                  items[i],
                  style: TextStyle(
                    color: isActive
                        ? Colors.white
                        : (isDark
                            ? AppColors.textDark
                            : AppColors.textMuted),
                    fontSize: 13,
                    fontWeight:
                        isActive ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Success Overlay ─────────────────────────────────────────────────────────

class DifficultyBadge extends StatelessWidget {
  final String label;

  const DifficultyBadge({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    Color c;
    switch (label.toLowerCase()) {
      case 'easy':
        c = AppColors.success;
        break;
      case 'hard':
        c = AppColors.error;
        break;
      default:
        c = AppColors.warning;
    }

    return TagBadge(
      label: label,
      color: c,
      small: true,
    );
  }
}
