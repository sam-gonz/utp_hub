import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';

class FrostedDock extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const FrostedDock({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': LucideIcons.layoutGrid, 'label': 'Inicio'},
      {'icon': LucideIcons.calendarDays, 'label': 'Clases'},
      {'icon': LucideIcons.checkSquare, 'label': 'Moodle'},
      {'icon': LucideIcons.messageSquare, 'label': 'Teams'},
      {'icon': LucideIcons.graduationCap, 'label': 'Kardex'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(
          top: BorderSide(
            color: AppTheme.borderSubtle,
            width: 1.0,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Row(
                children: List.generate(items.length, (idx) {
                  final isSelected = selectedIndex == idx;
                  final item = items[idx];

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onItemSelected(idx);
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: isSelected
                                  ? AppTheme.pastelSageText
                                  : Colors.transparent,
                              width: 2.0,
                            ),
                          ),
                          color: isSelected
                              ? AppTheme.pastelSage.withValues(alpha: 0.35)
                              : Colors.transparent,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              item['icon'] as IconData,
                              size: 18,
                              color: isSelected
                                  ? AppTheme.textPrimary
                                  : AppTheme.textMuted,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item['label'] as String,
                              style: GoogleFonts.nunito(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppTheme.textPrimary
                                    : AppTheme.textMuted,
                                letterSpacing: 0.1,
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
        ),
      ),
    );
  }
}
