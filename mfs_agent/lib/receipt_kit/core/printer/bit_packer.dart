import 'dart:isolate';
import 'dart:typed_data';

import 'escpos_encoder.dart';
import 'printer_profile.dart';

/// RGBA pixels → the 1-bit layouts ESC/POS wants. Pure functions, so they
/// run in an isolate ([packBandsInIsolate]) with the pixels handed over by
/// `TransferableTypedData` rather than copied.
///
/// A pixel is black when its luma is below [defaultThreshold]. The canvas was
/// painted on white, so alpha is ignored.
abstract final class BitPacker {
  BitPacker._();

  /// Dark enough for solid marks, light enough that anti-aliased edges and
  /// paper white stay blank (Tap Agent used 190 for logos; text wants less).
  static const int defaultThreshold = 160;

  static bool _isBlack(Uint8List rgba, int index, int threshold) {
    final luma =
        (rgba[index] * 299 + rgba[index + 1] * 587 + rgba[index + 2] * 114) ~/
        1000;
    return luma < threshold;
  }

  /// Row format, MSB first, each row padded to a whole number of bytes:
  /// `ceil(width / 8) * height` bytes. The input for `GS v 0`.
  static Uint8List packRows(
    Uint8List rgba, {
    required int width,
    required int height,
    int threshold = defaultThreshold,
  }) {
    final bytesPerLine = (width + 7) ~/ 8;
    final out = Uint8List(bytesPerLine * height);
    for (var y = 0; y < height; y++) {
      final rowBase = y * bytesPerLine;
      final pixelBase = y * width * 4;
      for (var x = 0; x < width; x++) {
        if (_isBlack(rgba, pixelBase + x * 4, threshold)) {
          out[rowBase + (x >> 3)] |= 0x80 >> (x & 7);
        }
      }
    }
    return out;
  }

  /// Column format for one `ESC *` 24-dot stripe starting at [top]: for each
  /// x, 3 bytes covering 24 vertical dots, MSB the top one. Rows past
  /// [height] are blank.
  static Uint8List packStripe(
    Uint8List rgba, {
    required int width,
    required int height,
    required int top,
    int threshold = defaultThreshold,
  }) {
    final out = Uint8List(width * 3);
    for (var x = 0; x < width; x++) {
      for (var b = 0; b < 3; b++) {
        var packed = 0;
        for (var bit = 0; bit < 8; bit++) {
          final y = top + b * 8 + bit;
          if (y >= height) break;
          if (_isBlack(rgba, (y * width + x) * 4, threshold)) {
            packed |= 0x80 >> bit;
          }
        }
        out[x * 3 + b] = packed;
      }
    }
    return out;
  }

  /// Every band of one RGBA slice as ready-to-send ESC/POS commands for
  /// [profile]: `ESC *` stripes of 24 rows, or `GS v 0` bands of
  /// `profile.bandRows`. [width] must equal `profile.dotsPerLine`.
  static List<Uint8List> packBands(
    Uint8List rgba, {
    required int width,
    required int height,
    required PrinterProfile profile,
    int threshold = defaultThreshold,
  }) {
    assert(width == profile.dotsPerLine, 'slice width must be the line width');
    final bands = <Uint8List>[];
    switch (profile.rasterMode) {
      case PrinterRasterMode.escAsterisk24:
        for (var top = 0; top < height; top += EscPosEncoder.stripeRows) {
          bands.add(
            EscPosEncoder.escAsteriskStripe(
              packStripe(
                rgba,
                width: width,
                height: height,
                top: top,
                threshold: threshold,
              ),
              width,
            ),
          );
        }
      case PrinterRasterMode.gsV0Banded:
        final rows = packRows(
          rgba,
          width: width,
          height: height,
          threshold: threshold,
        );
        final bytesPerLine = profile.bytesPerLine;
        for (var top = 0; top < height; top += profile.bandRows) {
          final count = (height - top).clamp(0, profile.bandRows);
          bands.add(
            EscPosEncoder.gsV0Band(
              Uint8List.sublistView(
                rows,
                top * bytesPerLine,
                (top + count) * bytesPerLine,
              ),
              bytesPerLine,
              count,
            ),
          );
        }
    }
    return bands;
  }

  /// [packBands] on a worker isolate. [rgba] is moved, not copied: the
  /// caller must not touch it afterwards.
  static Future<List<Uint8List>> packBandsInIsolate(
    Uint8List rgba, {
    required int width,
    required int height,
    required PrinterProfile profile,
    int threshold = defaultThreshold,
  }) {
    final transfer = TransferableTypedData.fromList([rgba]);
    return Isolate.run(
      () => packBands(
        transfer.materialize().asUint8List(),
        width: width,
        height: height,
        profile: profile,
        threshold: threshold,
      ),
    );
  }
}
