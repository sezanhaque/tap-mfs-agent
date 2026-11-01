import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'kit_visual.dart';

/// The raster provider [KitVisualView] draws and [precacheKitVisual] warms: one
/// function, so both read the same image-cache entry. Decoded no larger than
/// its slot (height times pixel ratio), never the file's own size.
ImageProvider<Object> _provider(KitVisual visual, double devicePixelRatio) {
  final ImageProvider<Object> raw = visual is KitVisualNetwork
      ? CachedNetworkImageProvider(visual.url)
      : AssetImage(visual.sourceOrNull);
  return ResizeImage.resizeIfNeeded(
    null,
    (visual.size * devicePixelRatio).round(),
    raw,
  );
}

bool _isSvg(KitVisual visual) {
  final clean = visual.sourceOrNull.split(RegExp('[?#]')).first;
  return clean.toLowerCase().endsWith('.svg');
}

/// Draws a [KitVisual] `size` tall, width following the artwork; the stand-in
/// for Merchant's `AppVisualView`, cut to a bundled SVG or raster and a
/// network raster (a network SVG draws as a failure, as the print path does).
///
/// While loading it is an empty box of its final height; on failure a grey
/// broken-image glyph. [quiet] draws nothing in both cases, for a picture that
/// must not leave a hole or a glyph (the service logo on the paper).
class KitVisualView extends StatelessWidget {
  const KitVisualView({required this.visual, super.key, this.quiet = false});

  final KitVisual visual;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final size = visual.size;
    Widget slot() => SizedBox(height: size);
    Widget failed() => quiet
        ? const SizedBox.shrink()
        : Icon(
            Icons.broken_image_outlined,
            size: size > 48 ? 48 : size,
            color: const Color(0xFF909090),
          );

    final Widget child;
    if (_isSvg(visual)) {
      child = visual.isNetworkSource
          ? failed()
          : SvgPicture.asset(
              visual.sourceOrNull,
              height: size,
              fit: BoxFit.contain,
              placeholderBuilder: (_) =>
                  quiet ? const SizedBox.shrink() : slot(),
              errorBuilder: (_, _, _) => failed(),
            );
    } else {
      child = Image(
        image: _provider(visual, MediaQuery.devicePixelRatioOf(context)),
        height: size,
        fit: BoxFit.contain,
        frameBuilder: (_, image, frame, _) =>
            frame == null ? (quiet ? const SizedBox.shrink() : slot()) : image,
        errorBuilder: (_, _, _) => failed(),
      );
    }
    return SizedBox(height: size, child: child);
  }
}

/// Decodes a network raster up front so a capture does not go without it. Reads
/// the entry [KitVisualView] reads. Never throws: a failure is the view's to
/// hide. Bundled and SVG visuals load synchronously enough to need nothing.
Future<void> precacheKitVisual(
  KitVisual visual, {
  required BuildContext context,
}) async {
  if (visual is! KitVisualNetwork || _isSvg(visual)) return;
  await precacheImage(
    _provider(visual, MediaQuery.devicePixelRatioOf(context)),
    context,
    onError: (_, _) {},
  );
}
