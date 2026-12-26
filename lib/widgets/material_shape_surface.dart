import 'package:flutter/material.dart';
import 'package:material_new_shapes/material_new_shapes.dart';

class MaterialShapeSurface extends StatelessWidget {
  const MaterialShapeSurface({
    super.key,
    required this.shape,
    required this.size,
    this.gradient,
    this.color,
    this.child,
  }) : assert(color != null || gradient != null);

  final RoundedPolygon shape;
  final double size;
  final Gradient? gradient;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipPath(
        clipper: _RoundedPolygonClipper(shape),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: gradient == null ? color : null,
            gradient: gradient,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RoundedPolygonClipper extends CustomClipper<Path> {
  const _RoundedPolygonClipper(this.polygon);
  final RoundedPolygon polygon;

  @override
  Path getClip(Size size) {
    final unit = polygon.toPath();
    final matrix = Matrix4.diagonal3Values(size.width, size.height, 1);
    return unit.transform(matrix.storage);
  }

  @override
  bool shouldReclip(covariant _RoundedPolygonClipper oldClipper) =>
      oldClipper.polygon != polygon;
}
