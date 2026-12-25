import 'package:flutter/widgets.dart';

/// Anchor for a portal transition.
///
/// Accepts an [Alignment], [Offset], or [Rect]. Named constructors keep call
/// sites typed; [GyPortalOrigin.maybeFrom] also accepts those raw values so
/// routes can take `origin: Alignment.bottomCenter` or a tap [Offset].
class GyPortalOrigin {
  const GyPortalOrigin._({this.alignment, this.offset, this.rect});

  /// Aligns the origin inside the transition box.
  const GyPortalOrigin.alignment(Alignment alignment)
      : this._(alignment: alignment);

  /// Pixel offset in the transition's local coordinates.
  const GyPortalOrigin.offset(Offset offset) : this._(offset: offset);

  /// Pixel rect in the transition's local coordinates.
  const GyPortalOrigin.rect(Rect rect) : this._(rect: rect);

  /// Alignment origin, if this value was created from one.
  final Alignment? alignment;

  /// Offset origin, if this value was created from one.
  final Offset? offset;

  /// Rect origin, if this value was created from one.
  final Rect? rect;

  /// Converts [Alignment], [Offset], [Rect], or [GyPortalOrigin] to an origin.
  static GyPortalOrigin? maybeFrom(Object? origin) {
    if (origin == null) {
      return null;
    }
    if (origin is GyPortalOrigin) {
      return origin;
    }
    if (origin is Alignment) {
      return GyPortalOrigin.alignment(origin);
    }
    if (origin is Offset) {
      return GyPortalOrigin.offset(origin);
    }
    if (origin is Rect) {
      return GyPortalOrigin.rect(origin);
    }
    throw ArgumentError.value(
      origin,
      'origin',
      'Expected Alignment, Offset, Rect, or GyPortalOrigin.',
    );
  }

  /// Local pixel offset for [size]. Defaults to the centre.
  Offset resolveOffset(Size size) {
    if (offset != null) {
      return offset!;
    }
    if (rect != null) {
      return rect!.center;
    }
    final resolved = alignment ?? Alignment.center;
    return resolved.alongSize(size);
  }

  /// Local rect for [size]. Point origins expand to a small squircle seed.
  Rect resolveRect(Size size, {double seed = 56}) {
    if (rect != null) {
      return rect!;
    }
    final center = resolveOffset(size);
    return Rect.fromCenter(center: center, width: seed, height: seed);
  }
}

/// Builds a local [Offset] origin from a tap inside [context].
Offset gyPortalLocalTap(BuildContext context, TapDownDetails details) {
  final box = context.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) {
    return details.localPosition;
  }
  return box.globalToLocal(details.globalPosition);
}

/// Builds a local [Rect] from [context]'s render box, in [ancestor] space.
Rect? gyPortalRectOf(BuildContext context, {BuildContext? ancestor}) {
  final box = context.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) {
    return null;
  }
  final origin = ancestor == null
      ? box.localToGlobal(Offset.zero)
      : box.localToGlobal(
          Offset.zero,
          ancestor: ancestor.findRenderObject(),
        );
  return origin & box.size;
}
