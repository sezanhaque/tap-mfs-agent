import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The `RepaintBoundary` under [key] as a PNG, or `null` when the key is not
/// attached to one.
///
/// Captures exactly what the boundary paints, so anything that must not be in
/// the picture (a shimmer, an overlay) has to sit outside it.
///
/// With a [background] the picture is flattened onto it, so it is fully
/// opaque: a boundary whose size is not a whole number of device pixels
/// leaves its last row and column partly transparent, and transparency shows
/// black in most galleries and chat apps.
Future<Uint8List?> captureBoundaryPng(
  GlobalKey key, {
  double pixelRatio = 3,
  Color? background,
}) async {
  final boundary = key.currentContext?.findRenderObject();
  if (boundary is! RenderRepaintBoundary) return null;

  var image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    if (background != null) {
      final flattened = await _flatten(image, background);
      image.dispose();
      image = flattened;
    }
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

Future<ui.Image> _flatten(ui.Image image, Color background) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawColor(background, BlendMode.src)
    ..drawImage(image, Offset.zero, Paint());
  final picture = recorder.endRecording();
  try {
    return picture.toImage(image.width, image.height);
  } finally {
    picture.dispose();
  }
}
