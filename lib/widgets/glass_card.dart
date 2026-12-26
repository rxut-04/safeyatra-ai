import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/colors.dart';

/// Brutalist Minimalist + Frosted Glass Surface:
/// - Sharp 6px corners + 1.5px pitch-black border + hard offset shadow
/// - Real BackdropFilter frosted blur + translucent specular gradient
/// - Tactile press physics (depresses into its hard shadow when tapped)
class GlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final bool enableBlur;
  final Color? tint;
  final Color borderColor;
  final Color? shadowColor;
  final double shadowOffset;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 6,
    this.blur = 14,
    this.enableBlur = true,
    this.tint,
    this.borderColor = AppColors.trueBlack,
    this.shadowColor,
    this.shadowOffset = 3.5,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);
    final fill = widget.tint ?? AppColors.glassFill;
    final offset = (_pressed && widget.onTap != null) ? 0.5 : widget.shadowOffset;
    final shift = (_pressed && widget.onTap != null)
        ? Offset(widget.shadowOffset - 0.5, widget.shadowOffset - 0.5)
        : Offset.zero;

    Widget content = Container(
      width: widget.width,
      height: widget.height,
      padding: widget.padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            fill,
            Color.alphaBlend(AppColors.glassHighlight, fill),
          ],
        ),
      ),
      child: widget.child,
    );

    if (widget.enableBlur) {
      content = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: widget.blur, sigmaY: widget.blur),
          child: content,
        ),
      );
    }

    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      margin: widget.margin ?? EdgeInsets.zero,
      transform: Matrix4.translationValues(shift.dx, shift.dy, 0),
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: widget.borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: widget.shadowColor ?? AppColors.trueBlack,
            offset: Offset(offset, offset),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((widget.borderRadius - 1.5).clamp(0, 20)),
        child: content,
      ),
    );

    if (widget.onTap == null) return box;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap?.call();
      },
      child: box,
    );
  }
}
