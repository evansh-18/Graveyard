import 'package:flutter/widgets.dart';

/// Builds a continuous-corner [RoundedSuperellipseBorder].
RoundedSuperellipseBorder gySquircleBorder({
  required double radius,
  BorderSide side = BorderSide.none,
}) {
  return RoundedSuperellipseBorder(
    borderRadius: BorderRadius.circular(radius),
    side: side,
  );
}

/// Clips [child] to a continuous superellipse squircle.
Widget gyClipSquircle({
  required double radius,
  required Widget child,
  Clip clipBehavior = Clip.antiAlias,
}) {
  return ClipRSuperellipse(
    borderRadius: BorderRadius.circular(radius),
    clipBehavior: clipBehavior,
    child: child,
  );
}

/// Shape for either a squircle or a circle.
ShapeBorder gyShapeBorder({
  required double radius,
  required bool circular,
  BorderSide side = BorderSide.none,
}) {
  if (circular) {
    return CircleBorder(side: side);
  }
  return gySquircleBorder(radius: radius, side: side);
}
