import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/colors.dart';

/// Brutalist Minimalist Top Navbar with optional segmented tab strip.
class TouristAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TouristAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.isLive = false,
    this.tabs,
    this.selectedTabIndex = 0,
    this.onTabSelected,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final bool isLive;
  final List<String>? tabs;
  final int selectedTabIndex;
  final ValueChanged<int>? onTabSelected;

  @override
  Size get preferredSize =>
      Size.fromHeight(tabs != null ? 104 : 62);

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: EdgeInsets.only(top: topPad),
          decoration: BoxDecoration(
            color: AppColors.concrete.withValues(alpha: 0.86),
            border: const Border(
              bottom: BorderSide(color: AppColors.trueBlack, width: 1.5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 58,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 8),
                      ] else if (Navigator.of(context).canPop()) ...[
                        _BrutalistNavIconBtn(
                          icon: Icons.arrow_back_rounded,
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 10),
                      ] else ...[
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.trueBlack,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: AppColors.trueBlack, width: 1.5),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.orange,
                                offset: Offset(2, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              'SY',
                              style: GoogleFonts.jetBrainsMono(
                                color: AppColors.trueWhite,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    title.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.1,
                                      color: AppColors.trueBlack,
                                    ),
                                  ),
                                ),
                                if (isLive) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.greenSafe,
                                      borderRadius: BorderRadius.circular(3),
                                      border: Border.all(
                                        color: AppColors.trueBlack,
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      'LIVE',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.trueWhite,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.orangeDark,
                                  letterSpacing: 0.4,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (actions != null) ...actions!,
                    ],
                  ),
                ),
              ),
              if (tabs != null && onTabSelected != null)
                Container(
                  height: 44,
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                  child: Row(
                    children: List.generate(tabs!.length, (i) {
                      final active = i == selectedTabIndex;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: i == tabs!.length - 1 ? 0 : 6),
                          child: GestureDetector(
                            onTap: () => onTabSelected!(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 140),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.trueBlack
                                    : AppColors.trueWhite.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: AppColors.trueBlack,
                                  width: 1.4,
                                ),
                                boxShadow: active
                                    ? const [
                                        BoxShadow(
                                          color: AppColors.orange,
                                          offset: Offset(2, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  tabs![i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: active
                                        ? AppColors.trueWhite
                                        : AppColors.trueBlack,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrutalistNavIconBtn extends StatelessWidget {
  const _BrutalistNavIconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.trueWhite,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.trueBlack, width: 1.5),
          boxShadow: const [
            BoxShadow(color: AppColors.trueBlack, offset: Offset(2, 2)),
          ],
        ),
        child: Icon(icon, size: 18, color: AppColors.trueBlack),
      ),
    );
  }
}

class BrutalistHeaderAction extends StatelessWidget {
  const BrutalistHeaderAction({
    super.key,
    required this.icon,
    required this.onTap,
    this.accent = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: accent ? AppColors.orange : AppColors.trueWhite,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.trueBlack, width: 1.5),
            boxShadow: const [
              BoxShadow(color: AppColors.trueBlack, offset: Offset(2, 2)),
            ],
          ),
          child: Icon(
            icon,
            size: 18,
            color: accent ? AppColors.trueWhite : AppColors.trueBlack,
          ),
        ),
      ),
    );
  }
}
