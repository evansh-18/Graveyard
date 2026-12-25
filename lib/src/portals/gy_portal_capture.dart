import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Finds the nearest [RenderRepaintBoundary] at or above [object].
RenderRepaintBoundary? gyFindRepaintBoundary(RenderObject? object) {
  RenderObject? current = object;
  while (current != null) {
    if (current is RenderRepaintBoundary) {
      return current;
    }
    final parent = current.parent;
    current = parent is RenderObject ? parent : null;
  }
  return null;
}

/// Snapshots [boundary] after paint. Returns null when capture is unavailable.
ui.Image? gySnapshotBoundary(
  RenderRepaintBoundary? boundary, {
  double pixelRatio = 1,
}) {
  if (boundary == null || !boundary.hasSize || boundary.size.isEmpty) {
    return null;
  }
  try {
    return boundary.toImageSync(pixelRatio: pixelRatio);
  } catch (_) {
    return null;
  }
}

/// Snapshots the [RepaintBoundary] keyed by [key].
ui.Image? gySnapshotKey(GlobalKey key, {double pixelRatio = 1}) {
  final renderObject = key.currentContext?.findRenderObject();
  if (renderObject is RenderRepaintBoundary) {
    return gySnapshotBoundary(renderObject, pixelRatio: pixelRatio);
  }
  return gySnapshotBoundary(
    gyFindRepaintBoundary(renderObject),
    pixelRatio: pixelRatio,
  );
}

bool _isAncestor(RenderObject ancestor, RenderObject node) {
  RenderObject? current = node;
  while (current != null) {
    if (identical(current, ancestor)) {
      return true;
    }
    final parent = current.parent;
    current = parent is RenderObject ? parent : null;
  }
  return false;
}

/// Snapshots the previous route sitting under [context].
///
/// Each [ModalRoute] wraps its subtree in a [RepaintBoundary]. This walks the
/// overlay, skips the current route, and captures the largest remaining
/// boundary so portal shaders can sample the outgoing page.
ui.Image? gySnapshotRouteBackground(
  BuildContext context, {
  double pixelRatio = 1,
}) {
  final current = gyFindRepaintBoundary(context.findRenderObject());
  final overlay = Overlay.maybeOf(context);
  final overlayObject = overlay?.context.findRenderObject();
  if (overlayObject == null) {
    return null;
  }

  RenderRepaintBoundary? best;
  var bestArea = 0.0;
  void visit(RenderObject object) {
    if (object is RenderRepaintBoundary &&
        object.hasSize &&
        !object.size.isEmpty &&
        (current == null ||
            (!identical(object, current) &&
                !_isAncestor(current, object) &&
                !_isAncestor(object, current)))) {
      final area = object.size.width * object.size.height;
      if (area > bestArea) {
        bestArea = area;
        best = object;
      }
    }
    object.visitChildren(visit);
  }

  overlayObject.visitChildren(visit);
  return gySnapshotBoundary(best, pixelRatio: pixelRatio);
}

/// Solid placeholder used when a sampler image is missing.
ui.Image gySolidPortalImage(Color color) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 1, 1),
    Paint()..color = color,
  );
  return recorder.endRecording().toImageSync(1, 1);
}
