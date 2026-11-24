import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:agentapp/src/core/receipt/data/models/receipt_details_response_data_model.dart';
import 'package:agentapp/src/core/receipt/data/receipt_mapper.dart';
import 'package:agentapp/receipt_kit/core/printer/escpos_encoder.dart';
import 'package:agentapp/receipt_kit/core/printer/print_document.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_profile.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/printer/render/print_rasterizer.dart';
import 'package:agentapp/receipt_kit/receipt/app_receipt_branding_config.dart';
import 'package:agentapp/receipt_kit/receipt_printing/default_receipt_print_template.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual_raster.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _branding = ReceiptBrandingConfig(
  title: 'Money Receipt',
  footerText: 'This receipt has been generated electronically',
  ussdCode: '*733#',
  tapLogo: KitVisual.asset(path: 'assets/image/tap_logo_old.png', size: 56),
  paidStamp: KitVisual.asset(path: 'assets/image/paid_logo.png', size: 56),
);

const _profiles = [PrinterProfile.mm58, PrinterProfile.mm80];

/// Network sources never resolve in tests; assets really decode.
Future<ui.Image?> _resolve(
  PrintImageSource source, {
  required int maxWidth,
  required int maxHeight,
}) async => switch (source) {
  PrintAssetImage(:final path) => await rasterizeKitVisual(
    KitVisual.asset(path: path, size: maxHeight.toDouble()),
    maxWidth: maxWidth,
    maxHeight: maxHeight,
  ),
  _ => null,
};

ReceiptData _dpdcpr() {
  final json =
      jsonDecode(
            File(
              'test/fixtures/receipt/dpdcpr_receipt_download.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  return toReceiptData(ReceiptDetailsResponseDataModel.fromJson(json));
}

Future<PrintRaster> _render(
  WidgetTester tester,
  PrinterProfile profile,
  ReceiptData data,
) async {
  final doc = const DefaultReceiptPrintTemplate().build(data, _branding);
  return (await tester.runAsync(
    () => PrintRasterizer(
      profile: profile,
      fontFamily: 'Roboto',
      resolveImage: _resolve,
    ).render(doc),
  ))!;
}

/// Row y of every inked dot, as a set of rows that have any ink.
List<bool> _inkRows(PrintRaster raster) {
  final rows = <bool>[];
  for (final band in raster.bands) {
    final columns = band.sublist(5, band.length - 1);
    for (var r = 0; r < 24; r++) {
      final b = r ~/ 8;
      final mask = 0x80 >> (r % 8);
      var ink = false;
      for (var i = b; i < columns.length; i += 3) {
        if (columns[i] & mask != 0) {
          ink = true;
          break;
        }
      }
      rows.add(ink);
    }
  }
  return rows;
}

/// The stripes unpacked to a black-on-white image, for the golden.
Future<ui.Image> _toImage(PrintRaster raster, int width) {
  final height = raster.bands.length * 24;
  final rgba = Uint8List(width * height * 4)
    ..fillRange(0, width * height * 4, 255);
  for (var s = 0; s < raster.bands.length; s++) {
    final columns = raster.bands[s].sublist(5, raster.bands[s].length - 1);
    for (var x = 0; x < width; x++) {
      for (var r = 0; r < 24; r++) {
        if (columns[x * 3 + r ~/ 8] & (0x80 >> (r % 8)) != 0) {
          final i = ((s * 24 + r) * width + x) * 4;
          rgba[i] = rgba[i + 1] = rgba[i + 2] = 0;
        }
      }
    }
  }
  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    rgba,
    width,
    height,
    ui.PixelFormat.rgba8888,
    done.complete,
  );
  return done.future;
}

ReceiptData _synthetic() => ReceiptData(
  sections: [
    ReceiptSection(
      title: 'Long',
      rows: [
        for (var i = 0; i < 60; i++)
          ReceiptRow(
            label: 'Field $i',
            value:
                'alpha bravo charlie delta echo foxtrot golf hotel india '
                'juliet kilo lima mike november oscar papa quebec romeo '
                'sierra tango uniform victor whiskey xray yankee zulu $i',
          ),
      ],
    ),
  ],
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final loader = FontLoader('Roboto');
    for (final w in ['Regular', 'Medium', 'Bold', 'Black']) {
      loader.addFont(rootBundle.load('assets/font/Roboto-$w.ttf'));
    }
    await loader.load();
  });

  for (final profile in _profiles) {
    final dots = profile.dotsPerLine;
    group(profile.id, () {
      testWidgets('P1 nothing is cut', (tester) async {
        final raster = await _render(tester, profile, _dpdcpr());
        expect(raster.rows, greaterThan(0));
        expect(raster.bands.length, (raster.rows + 23) ~/ 24);
        final ink = _inkRows(raster);
        expect(ink.length, raster.bands.length * 24);
        final last = ink.lastIndexOf(true);
        expect(last, lessThan(ink.length - 4), reason: 'blank bottom margin');
        // The USSD block is the last block: ink within its own height.
        expect(ink.sublist(ink.length - 80).contains(true), isTrue);
      });

      testWidgets('P2 stripe width is the profile dots', (tester) async {
        final raster = await _render(tester, profile, _dpdcpr());
        for (final band in raster.bands) {
          expect(band.sublist(0, 5), [
            0x1B,
            0x2A,
            0x21,
            dots & 0xFF,
            dots >> 8,
          ]);
          expect(band.length, 5 + dots * 3 + 1);
        }
      });

      testWidgets('P3 golden', (tester) async {
        final raster = await _render(tester, profile, _dpdcpr());
        final image = (await tester.runAsync(() => _toImage(raster, dots)))!;
        await expectLater(
          image,
          matchesGoldenFile('../../goldens/dpdcpr_${profile.id}.png'),
        );
      });

      testWidgets('P4 long receipt renders completely in small slices', (
        tester,
      ) async {
        final raster = await _render(tester, profile, _synthetic());
        expect(raster.rows, greaterThan(PrintRasterizer.defaultSliceRows * 3));
        expect(
          dots * PrintRasterizer.defaultSliceRows * 4,
          lessThanOrEqualTo(2 * 1024 * 1024),
        );
        final ink = _inkRows(raster);
        expect(ink.lastIndexOf(true), lessThan(ink.length - 4));
      });

      testWidgets('P5 ignores text scale and brightness', (tester) async {
        final base = await _render(tester, profile, _dpdcpr());
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final other = await _render(tester, profile, _dpdcpr());
        expect(other.rows, base.rows);
        for (var i = 0; i < base.bands.length; i++) {
          expect(
            other.bands[i],
            orderedEquals(base.bands[i]),
            reason: 'band $i',
          );
        }
      });

      testWidgets('E4 full job is structurally the proven one', (tester) async {
        final raster = await _render(tester, profile, _dpdcpr());
        final job = EscPosEncoder.job(profile, raster.bands);
        expect(job.sublist(0, 5), [0x1B, 0x40, 0x1B, 0x33, 0x18]);
        expect(job.sublist(job.length - 5), [0x1B, 0x32, 0x0A, 0x0A, 0x0A]);
        final stripes = raster.bands.length;
        expect(job.length, 5 + stripes * (5 + dots * 3 + 1) + 5);
        var offset = 5;
        for (var i = 0; i < stripes; i++) {
          expect(job.sublist(offset, offset + 5), [
            0x1B,
            0x2A,
            0x21,
            dots & 0xFF,
            dots >> 8,
          ]);
          offset += 5 + dots * 3 + 1;
        }
      });
    });
  }
}
