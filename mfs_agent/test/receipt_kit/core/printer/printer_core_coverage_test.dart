import 'dart:typed_data';

import 'package:agentapp/receipt_kit/core/printer/bit_packer.dart';
import 'package:agentapp/receipt_kit/core/printer/escpos_encoder.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_profile.dart';
import 'package:flutter_test/flutter_test.dart';

/// Extra Tap Agent coverage on top of the ported Merchant tests: exact
/// bytes, padding, golden command layouts and a band -> pixel round trip.

bool Function(int, int) _pattern = (x, y) => (x * 7 + y * 13) % 5 == 0;

Uint8List _rgba(int width, int height, bool Function(int x, int y) black) {
  final out = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      final v = black(x, y) ? 0 : 0xFF;
      out[i] = v;
      out[i + 1] = v;
      out[i + 2] = v;
      out[i + 3] = 0xFF;
    }
  }
  return out;
}

/// Decodes a concatenation of ESC * stripes back to a pixel matrix.
List<List<bool>> _decodeStripes(Uint8List bytes, int width, int height) {
  final img = List.generate(height, (_) => List.filled(width, false));
  var o = 0;
  var top = 0;
  while (o < bytes.length) {
    expect(bytes.sublist(o, o + 3), [0x1B, 0x2A, 33], reason: 'stripe at $o');
    final w = bytes[o + 3] | (bytes[o + 4] << 8);
    expect(w, width);
    o += 5;
    for (var x = 0; x < w; x++) {
      for (var b = 0; b < 3; b++) {
        for (var bit = 0; bit < 8; bit++) {
          final y = top + b * 8 + bit;
          final on = bytes[o + x * 3 + b] & (0x80 >> bit) != 0;
          if (y < height) {
            img[y][x] = on;
          } else {
            expect(on, isFalse, reason: 'row $y is past the image');
          }
        }
      }
    }
    o += w * 3;
    expect(bytes[o], 0x0A);
    o += 1;
    top += 24;
  }
  expect(top, greaterThanOrEqualTo(height));
  return img;
}

/// Decodes a concatenation of GS v 0 bands; also checks each band's size.
List<List<bool>> _decodeBands(Uint8List bytes, int width, int bandRows) {
  final img = <List<bool>>[];
  var o = 0;
  while (o < bytes.length) {
    expect(bytes.sublist(o, o + 4), [0x1D, 0x76, 0x30, 0x00]);
    final bpl = bytes[o + 4] | (bytes[o + 5] << 8);
    final rows = bytes[o + 6] | (bytes[o + 7] << 8);
    expect(bpl, (width + 7) ~/ 8);
    expect(rows, lessThanOrEqualTo(bandRows));
    o += 8;
    for (var y = 0; y < rows; y++) {
      img.add([
        for (var x = 0; x < width; x++)
          bytes[o + y * bpl + (x >> 3)] & (0x80 >> (x & 7)) != 0,
      ]);
    }
    o += bpl * rows;
  }
  return img;
}

Uint8List _concat(List<Uint8List> parts) =>
    Uint8List.fromList([for (final p in parts) ...p]);

void main() {
  group('BitPacker exact bytes', () {
    test('10 px wide pads to 2 bytes per row, padding bits stay 0', () {
      final rows = BitPacker.packRows(
        _rgba(10, 2, (x, y) => y == 0 || x == 9),
        width: 10,
        height: 2,
      );
      expect(rows, [0xFF, 0xC0, 0x00, 0x40]);
    });

    test('all-black and all-white rows', () {
      final rows = BitPacker.packRows(
        _rgba(16, 2, (x, y) => y == 0),
        width: 16,
        height: 2,
      );
      expect(rows, [0xFF, 0xFF, 0x00, 0x00]);
      // 10 px all black: padding bits must not turn on.
      expect(
        BitPacker.packRows(_rgba(10, 1, (_, _) => true), width: 10, height: 1),
        [0xFF, 0xC0],
      );
    });

    test('packStripe: all-black column, blank past the image', () {
      final stripe = BitPacker.packStripe(
        _rgba(1, 12, (_, _) => true),
        width: 1,
        height: 12,
        top: 0,
      );
      expect(stripe, [0xFF, 0xF0, 0x00]);
    });

    test('alpha is ignored: transparent black is still black', () {
      final px = Uint8List.fromList([0, 0, 0, 0]);
      expect(BitPacker.packRows(px, width: 1, height: 1), [0x80]);
    });
  });

  group('EscPosEncoder golden bytes', () {
    test('job header: init, and ESC 3 24 only for ESC *', () {
      expect(EscPosEncoder.jobHeader(PrinterProfile.mm58), [
        0x1B, 0x40, 0x1B, 0x33, 0x18, //
      ]);
      expect(
        EscPosEncoder.jobHeader(
          PrinterProfile.mm58.copyWith(
            rasterMode: PrinterRasterMode.gsV0Banded,
          ),
        ),
        [0x1B, 0x40],
      );
    });

    test('ESC * stripe layout: header, w*3 data bytes, LF', () {
      final cols = Uint8List.fromList(List.generate(300 * 3, (i) => i & 0xFF));
      final s = EscPosEncoder.escAsteriskStripe(cols, 300);
      expect(s.sublist(0, 5), [0x1B, 0x2A, 0x21, 0x2C, 0x01]);
      expect(s.sublist(5, s.length - 1), cols);
      expect(s.last, 0x0A);
      expect(s.length, 5 + 900 + 1);
    });

    test('GS v 0 header is little-endian in both dimensions', () {
      final band = EscPosEncoder.gsV0Band(Uint8List(300 * 258), 300, 258);
      expect(band.sublist(0, 8), [
        0x1D,
        0x76,
        0x30,
        0x00,
        0x2C,
        0x01,
        0x02,
        0x01,
      ]);
      expect(band.length, 8 + 300 * 258);
    });

    test('footer: ESC 2, feed LFs, GS V 0 only with a cutter', () {
      expect(EscPosEncoder.jobFooter(PrinterProfile.mm58), [
        0x1B, 0x32, 0x0A, 0x0A, 0x0A, //
      ]);
      final cut = PrinterProfile.mm58.copyWith(
        supportsCut: true,
        feedLinesAfter: 0,
      );
      expect(EscPosEncoder.jobFooter(cut), [0x1B, 0x32, 0x1D, 0x56, 0x00]);
      expect(
        EscPosEncoder.jobFooter(PrinterProfile.mm58).contains(0x56),
        isFalse,
      );
    });

    test('empty job is just header + footer', () {
      expect(EscPosEncoder.job(PrinterProfile.mm58, const []), [
        0x1B, 0x40, 0x1B, 0x33, 0x18, 0x1B, 0x32, 0x0A, 0x0A, 0x0A, //
      ]);
    });
  });

  group('banding round trip', () {
    for (final profile in [PrinterProfile.mm58, PrinterProfile.mm80]) {
      test('ESC * stripes reproduce the image (${profile.id})', () {
        const height = 130; // not a multiple of 24
        final w = profile.dotsPerLine;
        final bands = BitPacker.packBands(
          _rgba(w, height, _pattern),
          width: w,
          height: height,
          profile: profile,
        );
        expect(bands.length, (height + 23) ~/ 24);
        for (final b in bands) {
          expect(b.length, 5 + w * 3 + 1, reason: 'every stripe is 24 rows');
        }
        final img = _decodeStripes(_concat(bands), w, height);
        for (var y = 0; y < height; y++) {
          for (var x = 0; x < w; x++) {
            expect(img[y][x], _pattern(x, y), reason: '($x,$y)');
          }
        }
      });

      test('GS v 0 bands reproduce the image and respect bandRows '
          '(${profile.id})', () {
        const height = 500;
        final w = profile.dotsPerLine;
        final p = profile.copyWith(rasterMode: PrinterRasterMode.gsV0Banded);
        final bands = BitPacker.packBands(
          _rgba(w, height, _pattern),
          width: w,
          height: height,
          profile: p,
        );
        expect(bands.length, (height + p.bandRows - 1) ~/ p.bandRows);
        final img = _decodeBands(_concat(bands), w, p.bandRows);
        expect(img.length, height);
        for (var y = 0; y < height; y++) {
          for (var x = 0; x < w; x++) {
            expect(img[y][x], _pattern(x, y), reason: '($x,$y)');
          }
        }
      });
    }

    test('a smaller bandRows is honoured', () {
      const p = PrinterProfile(
        id: 'x',
        paperWidthMm: 58,
        dotsPerLine: 384,
        rasterMode: PrinterRasterMode.gsV0Banded,
        bandRows: 48,
      );
      final bands = BitPacker.packBands(
        _rgba(384, 100, _pattern),
        width: 384,
        height: 100,
        profile: p,
      );
      expect(bands.length, 3);
      expect(bands.map((b) => b[6]), [48, 48, 4]);
      final img = _decodeBands(_concat(bands), 384, 48);
      expect(img.length, 100);
    });
  });

  group('PrinterProfile presets', () {
    test('mm58 and mm80 defaults', () {
      for (final (p, dots, bytes) in [
        (PrinterProfile.mm58, 384, 48),
        (PrinterProfile.mm80, 576, 72),
      ]) {
        expect(p.dotsPerLine, dots);
        expect(p.bytesPerLine, bytes);
        expect(p.chunkSize, 512);
        expect(p.chunkDelayMs, 10);
        expect(p.feedLinesAfter, 3);
        expect(p.supportsCut, isFalse);
        expect(p.rasterMode, PrinterRasterMode.escAsterisk24);
      }
      expect(PrinterProfile.byId('unknown'), PrinterProfile.mm58);
      expect(PrinterProfile.byId('mm80'), PrinterProfile.mm80);
    });
  });
}
