import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:agentapp/receipt_kit/core/printer/bit_packer.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_profile.dart';

/// White canvas with the pixels in [black] (x, y) set to black.
Uint8List _canvas(int width, int height, Set<(int, int)> black) {
  final rgba = Uint8List(width * height * 4)
    ..fillRange(0, width * height * 4, 0xFF);
  for (final (x, y) in black) {
    final i = (y * width + x) * 4;
    rgba[i] = 0;
    rgba[i + 1] = 0;
    rgba[i + 2] = 0;
  }
  return rgba;
}

void main() {
  group('packRows', () {
    test('MSB is the leftmost pixel; rows pad to whole bytes', () {
      final rows = BitPacker.packRows(
        _canvas(7, 2, {(0, 0), (6, 1)}),
        width: 7,
        height: 2,
      );
      expect(rows, [0x80, 0x02]);
    });

    test('widths not divisible by 8 pad without shifting data', () {
      for (final width in [9, 13, 384, 576]) {
        final rows = BitPacker.packRows(
          _canvas(width, 1, {(width - 1, 0)}),
          width: width,
          height: 1,
        );
        expect(rows.length, (width + 7) ~/ 8, reason: 'width $width');
        final lastBit = 0x80 >> ((width - 1) & 7);
        expect(rows.last, lastBit, reason: 'width $width');
        expect(rows.sublist(0, rows.length - 1).every((b) => b == 0), isTrue);
      }
    });

    test('threshold decides grey', () {
      final grey = Uint8List.fromList([150, 150, 150, 255]);
      expect(BitPacker.packRows(grey, width: 1, height: 1), [0x80]);
      expect(BitPacker.packRows(grey, width: 1, height: 1, threshold: 100), [
        0,
      ]);
    });
  });

  group('packStripe', () {
    test('three bytes per column, top dot in the MSB of the first byte', () {
      final stripe = BitPacker.packStripe(
        _canvas(2, 24, {(0, 0), (1, 23), (1, 8)}),
        width: 2,
        height: 24,
        top: 0,
      );
      expect(stripe, [0x80, 0x00, 0x00, 0x00, 0x80, 0x01]);
    });

    test('rows past the image are blank', () {
      final stripe = BitPacker.packStripe(
        _canvas(1, 30, {(0, 29)}),
        width: 1,
        height: 30,
        top: 24,
      );
      expect(stripe, [0x04, 0x00, 0x00]);
    });
  });

  group('packBands', () {
    test('ESC * mode yields one stripe per 24 rows, last one partial', () {
      final bands = BitPacker.packBands(
        _canvas(384, 50, const {}),
        width: 384,
        height: 50,
        profile: PrinterProfile.mm58,
      );
      expect(bands.length, 3);
      expect(bands.first.length, 5 + 384 * 3 + 1);
      expect(bands.first.sublist(0, 3), [0x1B, 0x2A, 33]);
    });

    test('GS v 0 mode yields bands of bandRows, last one partial', () {
      final profile = PrinterProfile.mm80.copyWith(
        rasterMode: PrinterRasterMode.gsV0Banded,
      );
      final bands = BitPacker.packBands(
        _canvas(576, 500, {(575, 499)}),
        width: 576,
        height: 500,
        profile: profile,
      );
      expect(bands.length, 3);
      expect(bands[0].sublist(6, 8), [240, 0]);
      expect(bands[2].sublist(6, 8), [20, 0]);
      expect(bands[2].length, 8 + 72 * 20);
      expect(bands[2].last, 0x01);
    });
  });

  test('packBandsInIsolate matches packBands', () async {
    final pixels = _canvas(384, 48, {(3, 3), (383, 47)});
    final direct = BitPacker.packBands(
      Uint8List.fromList(pixels),
      width: 384,
      height: 48,
      profile: PrinterProfile.mm58,
    );
    final remote = await BitPacker.packBandsInIsolate(
      pixels,
      width: 384,
      height: 48,
      profile: PrinterProfile.mm58,
    );
    expect(remote.length, direct.length);
    for (var i = 0; i < direct.length; i++) {
      expect(remote[i], orderedEquals(direct[i]));
    }
  });
}
