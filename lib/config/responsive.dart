import 'package:flutter/material.dart';

/// Percentage-based responsive layout (390 × 844 baseline, matching KumbhConnect).
class Responsive {
  const Responsive._(this.width, this.height);

  static const design = Responsive._(390, 844);

  final double width;
  final double height;

  factory Responsive.of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Responsive._(size.width, size.height);
  }

  double get scale => (width / design.width).clamp(0.85, 1.25);

  bool get isCompact => width < 360;
  bool get isTablet => width >= 600;

  double wp(double percent) => width * percent / 100;
  double hp(double percent) => height * percent / 100;
  double rsp(double percentOfWidth) => wp(percentOfWidth).clamp(10, 42);
  double get minTouch => wp(R.touchTargetWp).clamp(44, 56);
  double radius(double percent) => wp(percent).clamp(8, 28);

  EdgeInsets padSymmetric({
    double horizontal = R.padMedium,
    double vertical = R.padSmall,
  }) =>
      EdgeInsets.symmetric(horizontal: wp(horizontal), vertical: wp(vertical));

  EdgeInsets padAll(double percent) => EdgeInsets.all(wp(percent));

  SizedBox vGap(double heightPercent) => SizedBox(height: hp(heightPercent));
  SizedBox hGap(double widthPercent) => SizedBox(width: wp(widthPercent));
}

abstract final class R {
  static const fsSmall = 3.08;
  static const fsMedium = 3.59;
  static const fsBody = 4.10;
  static const fsLarge = 5.13;
  static const fsXLarge = 6.15;
  static const fsXXLarge = 7.18;
  static const fsAppBar = 4.62;
  static const fsNavLabel = 2.56;
  static const fsMicro = 2.31;

  static const padSmall = 2.05;
  static const padMedium = 4.10;
  static const padLarge = 6.15;
  static const gapSmall = 2.05;
  static const gapMedium = 4.10;

  static const radiusSmall = 3.08;
  static const radiusMedium = 4.10;
  static const radiusLarge = 5.13;
  static const sheetRadius = 7.18;

  static const touchTargetWp = 11.28;
  static const iconAction = 6.15;
  static const iconBack = 5.13;
  static const bottomScrollPadHp = 18.5;
}

extension ResponsiveContext on BuildContext {
  Responsive get r => Responsive.of(this);
}
