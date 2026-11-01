import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:agentapp/receipt_kit/core/printer/escpos_encoder.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_profile.dart';

void main() {
  test('core commands are the proven bytes', () {
    expect(EscPosEncoder.init, [0x1B, 0x40]);
    expect(EscPosEncoder.defaultLineSpacing, [0x1B, 0x32]);
    expect(EscPosEncoder.lineSpacing(24), [0x1B, 0x33, 24]);
    expect(EscPosEncoder.feed(3), [0x0A, 0x0A, 0x0A]);
    expect(EscPosEncoder.cut, [0x1D, 0x56, 0x00]);
  });

  test('ESC * stripe header carries the column count little-endian', () {
    final columns = Uint8List(384 * 3)..fillRange(0, 3, 0xFF);
    final stripe = EscPosEncoder.escAsteriskStripe(columns, 384);

    expect(stripe.sublist(0, 5), [0x1B, 0x2A, 33, 384 & 0xFF, 384 >> 8]);
    expect(stripe.sublist(5, 8), [0xFF, 0xFF, 0xFF]);
    expect(stripe.last, 0x0A);
    expect(stripe.length, 5 + 384 * 3 + 1);

    final wide = EscPosEncoder.escAsteriskStripe(Uint8List(576 * 3), 576);
    expect(wide.sublist(3, 5), [576 & 0xFF, 576 >> 8]);
  });

  test('GS v 0 band header carries bytes per line and rows', () {
    final rows = Uint8List(48 * 240);
    final band = EscPosEncoder.gsV0Band(rows, 48, 240);

    expect(band.sublist(0, 8), [0x1D, 0x76, 0x30, 0x00, 48, 0, 240, 0]);
    expect(band.length, 8 + 48 * 240);

    final tall = EscPosEncoder.gsV0Band(Uint8List(72 * 300), 72, 300);
    expect(tall.sublist(6, 8), [300 & 0xFF, 300 >> 8]);
  });

  test('a job wraps the bands in reset, spacing, feeds and no cut', () {
    final job = EscPosEncoder.job(PrinterProfile.mm58, [
      Uint8List.fromList([0xAA]),
      Uint8List.fromList([0xBB, 0xCC]),
    ]);
    expect(job, [
      0x1B, 0x40, // ESC @
      0x1B, 0x33, 24, // ESC 3 24
      0xAA, 0xBB, 0xCC,
      0x1B, 0x32, // ESC 2
      0x0A, 0x0A, 0x0A,
    ]);
  });

  test('GS v 0 profiles skip the stripe spacing; cutters get a cut', () {
    final profile = PrinterProfile.mm80.copyWith(
      rasterMode: PrinterRasterMode.gsV0Banded,
      supportsCut: true,
      feedLinesAfter: 1,
    );
    final job = EscPosEncoder.job(profile, [
      Uint8List.fromList([1]),
    ]);
    expect(job, [0x1B, 0x40, 1, 0x1B, 0x32, 0x0A, 0x1D, 0x56, 0x00]);
  });
}
