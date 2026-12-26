import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/colors.dart';

/// Brutalist Minimalist Frosted Bottom Dock with elevated SOS trigger.
class NotchedBottomNav extends StatelessWidget {
  const NotchedBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onSosTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onSosTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, bottomInset + 10),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.glassTintBlack,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.trueBlack, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.trueBlack,
                        offset: Offset(4, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _DockItem(
                        index: 0,
                        selected: currentIndex == 0,
                        code: '01',
                        label: 'HUB',
                        icon: Icons.shield_outlined,
                        onTap: onTap,
                      ),
                      _DockItem(
                        index: 1,
                        selected: currentIndex == 1,
                        code: '02',
                        label: 'MAP',
                        icon: Icons.map_outlined,
                        onTap: onTap,
                      ),
                      _DockItem(
                        index: 2,
                        selected: currentIndex == 2,
                        code: '03',
                        label: 'ID',
                        icon: Icons.qr_code_2_rounded,
                        onTap: onTap,
                      ),
                      _DockItem(
                        index: 3,
                        selected: currentIndex == 3,
                        code: '04',
                        label: 'PORTAL',
                        icon: Icons.person_outline_rounded,
                        onTap: onTap,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {
              HapticFeedback.heavyImpact();
              onSosTap();
            },
            child: Container(
              width: 64,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.redAlert,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.trueBlack, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.trueBlack,
                    offset: Offset(4, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.sos_rounded,
                    color: AppColors.trueWhite,
                    size: 24,
                  ),
                  Text(
                    'ALERT',
                    style: GoogleFonts.jetBrainsMono(
                      color: AppColors.trueWhite,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.index,
    required this.selected,
    required this.code,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final String code;
  final String label;
  final IconData icon;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected
        ? AppColors.orange
        : AppColors.trueWhite.withValues(alpha: 0.72);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap(index);
        },
        child: Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.trueWhite.withValues(alpha: 0.10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
            border: selected
                ? Border.all(
                    color: AppColors.orange.withValues(alpha: 0.6),
                    width: 1,
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg, size: 19),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.jetBrainsMono(
                  color: fg,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
