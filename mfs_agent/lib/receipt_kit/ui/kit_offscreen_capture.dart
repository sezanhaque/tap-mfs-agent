import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'kit_boundary_capture.dart';

/// How far left of the screen the picture sits while it is captured.
const double _offscreen = 10000;

/// The capture itself; replaced in tests.
typedef CapturePng = Future<Uint8List?> Function(
  GlobalKey key, {
  Color? background,
});

/// Mounts [picture] offscreen in [overlay], waits for it to paint, captures it
/// as a white-backed PNG and unmounts it again, whatever happens.
///
/// [width] is the picture's box; its height follows the content. Images the
/// picture draws must be precached by the caller first, or the capture has
/// holes. `null` when [overlay] is gone while waiting; throws when the capture
/// itself fails or the boundary was not mounted.
Future<Uint8List?> captureOffscreenPng(
  OverlayState overlay,
  Widget picture, {
  required double width,
  CapturePng capture = captureBoundaryPng,
}) async {
  final key = GlobalKey(debugLabel: 'offscreenCapture');
  final entry = OverlayEntry(
    builder: (_) => MediaQuery.withNoTextScaling(
      child: Positioned(
        left: -_offscreen,
        top: 0,
        width: width,
        child: ExcludeSemantics(
          child: IgnorePointer(
            child: RepaintBoundary(key: key, child: picture),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  try {
    // Two frames: one to lay the picture out, one to paint it.
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    if (!overlay.mounted) return null;
    final bytes = await capture(key, background: Colors.white);
    if (bytes == null) throw StateError('The capture image was not mounted');
    return bytes;
  } finally {
    entry
      ..remove()
      ..dispose();
  }
}
