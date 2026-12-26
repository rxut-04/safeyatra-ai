import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/colors.dart';

enum SoftGlassTint { orange, red, yellow, green, obsidian, platinum }

class SoftGlassTile extends StatefulWidget {
  const SoftGlassTile({
    super.key,
    required this.size,
    required this.icon,
    required this.onTap,
    this.iconSize,
    this.tint = SoftGlassTint.orange,
  });

  final double size;
  final IconData icon;
  final VoidCallback onTap;
  final double? iconSize;
  final SoftGlassTint tint;

  @override
  State<SoftGlassTile> createState() => _SoftGlassTileState();
}

class _SoftGlassTileState extends State<SoftGlassTile> {
  bool _pressed = false;

  Color _baseColor() {
    switch (widget.tint) {
      case SoftGlassTint.red:
        return AppColors.redAlert;
      case SoftGlassTint.yellow:
        return AppColors.yellowAlert;
      case SoftGlassTint.green:
        return AppColors.greenSafe;
      case SoftGlassTint.obsidian:
        return AppColors.trueBlack;
      case SoftGlassTint.platinum:
        return AppColors.trueWhite.withValues(alpha: 0.78);
      case SoftGlassTint.orange:
        return AppColors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final radius = BorderRadius.circular(6);
    final iconColor = widget.tint == SoftGlassTint.platinum
        ? AppColors.trueBlack
        : AppColors.trueWhite;
    final offset = _pressed ? 0.5 : 3.0;
    final shift = _pressed ? const Offset(2.5, 2.5) : Offset.zero;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        width: s,
        height: s,
        transform: Matrix4.translationValues(shift.dx, shift.dy, 0),
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: AppColors.trueBlack, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.trueBlack,
              offset: Offset(offset, offset),
              blurRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4.5),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              color: _baseColor(),
              child: Center(
                child: Icon(
                  widget.icon,
                  size: widget.iconSize ?? s * 0.42,
                  color: iconColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
