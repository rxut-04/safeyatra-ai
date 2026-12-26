import 'package:flutter/material.dart';
import '../config/colors.dart';

/// Architectural Swiss grid + subtle ambient glow orbs so BackdropFilter
/// frosted glass cards have real depth and refraction behind them.
class GridBackground extends StatelessWidget {
  const GridBackground({
    super.key,
    this.spacing = 36.0,
    this.opacity = 0.06,
  });

  final double spacing;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.concrete),
        // Subtle ambient orbs for frosted glass refraction
        Positioned(
          top: -90,
          right: -70,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.orange.withValues(alpha: 0.16),
                  AppColors.orange.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 80,
          left: -80,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.trueBlack.withValues(alpha: 0.08),
                  AppColors.trueBlack.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        CustomPaint(
          painter: _GridPainter(spacing: spacing, opacity: opacity),
          size: Size.infinite,
        ),
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.spacing, required this.opacity});

  final double spacing;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.trueBlack.withValues(alpha: opacity)
      ..strokeWidth = 0.6;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.spacing != spacing || oldDelegate.opacity != opacity;
}
