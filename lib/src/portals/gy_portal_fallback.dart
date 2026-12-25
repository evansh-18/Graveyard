import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../foundation/gy_radii.dart';
import 'gy_portal_kind.dart';
import 'gy_portal_origin.dart';

/// Paints a crisp canvas fallback when fragment shaders cannot run.
class GyPortalFallbackPainter extends CustomPainter {
  GyPortalFallbackPainter({
    required this.kind,
    required this.progress,
    required this.origin,
    required this.color,
    required this.canvasColor,
    required this.radius,
    this.from,
    this.to,
  });

  final GyPortalKind kind;
  final double progress;
  final GyPortalOrigin origin;
  final Color color;
  final Color canvasColor;
  final double radius;
  final ui.Image? from;
  final ui.Image? to;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final rect = Offset.zero & size;
    _drawImage(canvas, from, rect);
    if (to == null) {
      _drawMaskFallback(canvas, size, t);
      return;
    }

    switch (kind) {
      case GyPortalKind.liquidRipple:
      case GyPortalKind.circularInk:
        _clipReveal(canvas, size, t, organic: kind == GyPortalKind.circularInk);
      case GyPortalKind.burnDissolve:
      case GyPortalKind.particleDisintegration:
      case GyPortalKind.pixelateMorph:
        canvas.saveLayer(rect, Paint()..color = Color.fromRGBO(0, 0, 0, t));
        _drawImage(canvas, to, rect);
        canvas.restore();
      case GyPortalKind.genie:
      case GyPortalKind.liquidMetaball:
      case GyPortalKind.sharedHeroBlur:
        _paintHero(canvas, size, t);
      case GyPortalKind.pageCurl:
        _paintCurl(canvas, size, t);
      case GyPortalKind.glassLensSweep:
        _paintSweep(canvas, size, t);
    }
  }

  void _clipReveal(
    Canvas canvas,
    Size size,
    double t, {
    required bool organic,
  }) {
    final center = origin.resolveOffset(size);
    final maxR = _maxRadius(center, size);
    final radius = maxR * t * (organic ? 1.18 : 1.12);
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );
    _drawImage(canvas, to, Offset.zero & size);
    canvas.restore();
    if (t > 0 && t < 1) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = organic ? 10 : 6
          ..color = color.withValues(alpha: 0.35 * (1 - t)),
      );
    }
  }

  void _paintHero(Canvas canvas, Size size, double t) {
    final dest = origin.resolveRect(size);
    final current = Rect.lerp(dest, Offset.zero & size, t)!;
    final r = ui.lerpDouble(radius, 0, t)!;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = canvasColor.withValues(alpha: 0.35 * t),
    );
    canvas.save();
    canvas.clipPath(
      Path()
        ..addRSuperellipse(
          RSuperellipse.fromRectAndRadius(current, Radius.circular(r)),
        ),
    );
    _drawImage(canvas, to, current);
    canvas.restore();
  }

  void _paintCurl(Canvas canvas, Size size, double t) {
    final split = size.width * (1 - t);
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, split, size.height));
    _drawImage(canvas, from, Offset.zero & size);
    canvas.restore();
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(split, 0, size.width - split, size.height));
    _drawImage(canvas, to, Offset.zero & size);
    canvas.restore();
    canvas.drawRect(
      Rect.fromLTWH(split - 18, 0, 18, size.height),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(split - 18, 0),
          Offset(split, 0),
          [
            const Color(0x00000000),
            const Color(0x66000000),
          ],
        ),
    );
  }

  void _paintSweep(Canvas canvas, Size size, double t) {
    final x = size.width * t;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, x, size.height));
    _drawImage(canvas, to, Offset.zero & size);
    canvas.restore();
    canvas.drawRect(
      Rect.fromLTWH(x - 28, 0, 56, size.height),
      Paint()..color = color.withValues(alpha: 0.18),
    );
  }

  void _drawMaskFallback(Canvas canvas, Size size, double t) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = canvasColor.withValues(alpha: t),
    );
  }

  void _drawImage(Canvas canvas, ui.Image? image, Rect dst) {
    if (image == null) {
      canvas.drawRect(dst, Paint()..color = canvasColor);
      return;
    }
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  double _maxRadius(Offset center, Size size) {
    final corners = <Offset>[
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    var maxR = 0.0;
    for (final corner in corners) {
      maxR = math.max(maxR, (corner - center).distance);
    }
    return maxR;
  }

  @override
  bool shouldRepaint(GyPortalFallbackPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.kind != kind ||
        oldDelegate.from != from ||
        oldDelegate.to != to ||
        oldDelegate.origin != origin;
  }
}

/// Default squircle radius used by hero-style portal fallbacks.
double gyPortalHeroRadius(double? radius) => radius ?? GyRadii.card;
