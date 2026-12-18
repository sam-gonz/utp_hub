import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_theme.dart';

/// Kept under its original name for callers; now an opaque navigation rail.
class FrostedDock extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  const FrostedDock({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    const items = [
      (LucideIcons.house, 'Inicio'),
      (LucideIcons.calendarDays, 'Clases'),
      (LucideIcons.checkSquare, 'Tareas'),
      (LucideIcons.bell, 'Anuncios'),
      (LucideIcons.graduationCap, 'Kardex'),
    ];
    return ColoredBox(
      color: AppTheme.bgCard,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: AppTheme.lineDividerTop(),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: List.generate(items.length, (index) {
              final selected = index == selectedIndex;
              return Expanded(
                child: Semantics(
                  selected: selected,
                  child: TextButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      onItemSelected(index);
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      backgroundColor: selected
                          ? AppTheme.accentMuted
                          : Colors.transparent,
                      foregroundColor: selected
                          ? AppTheme.accentMinimal
                          : AppTheme.textSecondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(items[index].$1, size: 21),
                        const SizedBox(height: 4),
                        Text(
                          items[index].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
