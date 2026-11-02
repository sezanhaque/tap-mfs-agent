import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'kit_visual.dart';

/// How long a network picture may take before a print goes without it.
const Duration kitVisualRasterNetworkTimeout = Duration(seconds: 3);

/// Decodes a [KitVisual] (bundled SVG or raster, or a network raster) into a
/// [ui.Image] fitted inside `maxWidth x maxHeight`, aspect kept, on a
/// transparent background. `null` when it cannot be fetched or decoded. The
/// caller owns the image and must dispose it.
///
/// Deviation from Merchant: a network picture is fetched straight over
/// [fetchNetwork] (no disk cache, that is Merchant app code).
Future<ui.Image?> rasterizeKitVisual(
  KitVisual visual, {
  required int maxWidth,
  required int maxHeight,
  Future<Uint8List> Function(Uri uri, Duration timeout) fetchNetwork =
      fetchKitNetworkBytes,
}) async {
  final source = visual.sourceOrNull;
  final isSvg = _extensionOf(source) == 'svg';
  try {
    if (isSvg) {
      if (visual.isNetworkSource) return null;
      final info = await vg.loadPicture(SvgAssetLoader(source), null);
      try {
        return await _fitPicture(info.picture, info.size, maxWidth, maxHeight);
      } finally {
        info.picture.dispose();
      }
    }
    final Uint8List bytes;
    if (visual.isNetworkSource) {
      bytes = await fetchNetwork(
        Uri.parse(source),
        kitVisualRasterNetworkTimeout,
      );
    } else {
      bytes = (await rootBundle.load(source)).buffer.asUint8List();
    }
    return await _decodeFitted(bytes, maxWidth, maxHeight);
  } catch (_) {
    return null;
  }
}

/// GETs [uri] on a client it owns and force-closes it when done, so a slow
/// or hung request is aborted at [timeout] instead of running on.
Future<Uint8List> fetchKitNetworkBytes(Uri uri, Duration timeout) async {
  final client = HttpClient();
  try {
    return await (() async {
      final response = await (await client.getUrl(uri)).close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}', uri: uri);
      }
      return consolidateHttpClientResponseBytes(response);
    })().timeout(timeout);
  } finally {
    client.close(force: true);
  }
}

/// Decodes [bytes] no larger than the box, keeping the aspect ratio: the
/// codec is asked for the box height, and for the box width instead when
/// the picture is wider than it is tall relative to the box.
Future<ui.Image> _decodeFitted(
  Uint8List bytes,
  int maxWidth,
  int maxHeight,
) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    try {
      final wide = descriptor.width * maxHeight > descriptor.height * maxWidth;
      final codec = await descriptor.instantiateCodec(
        targetWidth: wide ? maxWidth : null,
        targetHeight: wide ? null : maxHeight,
      );
      try {
        return (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
}

Future<ui.Image> _fitPicture(
  ui.Picture picture,
  Size size,
  int maxWidth,
  int maxHeight,
) {
  final scale = size.width <= 0 || size.height <= 0
      ? 1.0
      : (maxWidth / size.width < maxHeight / size.height)
      ? maxWidth / size.width
      : maxHeight / size.height;
  final width = (size.width * scale).round().clamp(1, maxWidth);
  final height = (size.height * scale).round().clamp(1, maxHeight);

  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..scale(scale)
    ..drawPicture(picture);
  final scaled = recorder.endRecording();
  try {
    return scaled.toImage(width, height);
  } finally {
    scaled.dispose();
  }
}

/// The lower-cased extension of [path], ignoring any query or fragment.
String _extensionOf(String path) {
  final clean = path.split(RegExp('[?#]')).first;
  final dot = clean.lastIndexOf('.');
  if (dot < 0 || dot < clean.lastIndexOf('/')) return '';
  return clean.substring(dot + 1).toLowerCase();
}
