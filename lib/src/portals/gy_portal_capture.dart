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

/// Snapshots a parent surface that contains [context], used for route outgoing
/// frames. Walks to the overlay, then to the nearest repaint boundary.
ui.Image? gySnapshotRouteBackground(
  BuildContext context, {
  double pixelRatio = 1,
}) {
  final overlay = Overlay.maybeOf(context);
  final overlayObject = overlay?.context.findRenderObject();
  final fromOverlay = gyFindRepaintBoundary(overlayObject);
  final snapshot = gySnapshotBoundary(fromOverlay, pixelRatio: pixelRatio);
  if (snapshot != null) {
    return snapshot;
  }
  final root = WidgetsBinding.instance.rootElement?.renderObject;
  return gySnapshotBoundary(
    gyFindRepaintBoundary(root),
    pixelRatio: pixelRatio,
  );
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
