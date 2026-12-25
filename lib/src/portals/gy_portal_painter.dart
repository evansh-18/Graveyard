import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'gy_portal_kind.dart';
import 'gy_portal_origin.dart';

/// Paints a portal fragment shader with from/to snapshots.
class GyPortalShaderPainter extends CustomPainter {
  GyPortalShaderPainter({
    required this.shader,
    required this.kind,
    required this.progress,
    required this.origin,
    required this.color,
    required this.radius,
    required this.direction,
    required this.from,
    required this.to,
  });

  final ui.FragmentShader shader;
  final GyPortalKind kind;
  final double progress;
  final GyPortalOrigin origin;
  final Color color;
  final double radius;
  final Offset direction;
  final ui.Image from;
  final ui.Image to;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final originOffset = origin.resolveOffset(size);
    final originRect = origin.resolveRect(size);
    shader
      ..setImageSampler(0, from, filterQuality: FilterQuality.medium)
      ..setImageSampler(1, to, filterQuality: FilterQuality.medium)
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, progress)
      ..setFloat(3, originOffset.dx)
      ..setFloat(4, originOffset.dy)
      ..setFloat(5, originRect.left)
      ..setFloat(6, originRect.top)
      ..setFloat(7, originRect.right)
      ..setFloat(8, originRect.bottom)
      ..setFloat(9, color.r)
      ..setFloat(10, color.g)
      ..setFloat(11, color.b)
      ..setFloat(12, color.a)
      ..setFloat(13, radius)
      ..setFloat(14, direction.dx)
      ..setFloat(15, direction.dy);

    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(GyPortalShaderPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.from != from ||
        oldDelegate.to != to ||
        oldDelegate.kind != kind ||
        oldDelegate.color != color ||
        oldDelegate.radius != radius;
  }
}
