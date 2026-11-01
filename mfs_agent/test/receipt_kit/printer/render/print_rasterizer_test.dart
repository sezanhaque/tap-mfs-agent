import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:agentapp/receipt_kit/core/printer/print_document.dart';
import 'package:agentapp/receipt_kit/core/printer/printer_profile.dart';
import 'package:agentapp/receipt_kit/printer/render/print_rasterizer.dart';

/// A solid black square, so an image block is visibly rendered.
Future<ui.Image?> _square(
  PrintImageSource _, {
  required int maxWidth,
  required int maxHeight,
}) {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    const ui.Rect.fromLTWH(0, 0, 40, 40),
    ui.Paint()..color = const ui.Color(0xFF000000),
  );
  final picture = recorder.endRecording();
  return picture.toImage(40, 40);
}

/// A solid square of [color], so an image block is visibly rendered.
Future<ui.Image> _squareOf(ui.Color color) {
  final recorder = ui.PictureRecorder();
  ui.Canvas(
    recorder,
  ).drawRect(const ui.Rect.fromLTWH(0, 0, 40, 40), ui.Paint()..color = color);
  final picture = recorder.endRecording();
  return picture.toImage(40, 40);
}

/// Mid grey (luma 175): black at the image threshold of 190, white at the
/// text threshold of 160.
Future<ui.Image?> _grey(
  PrintImageSource _, {
  required int maxWidth,
  required int maxHeight,
}) => _squareOf(const ui.Color(0xFFAFAFAF));

/// Black dots in the stripes of [raster], as (x, y) within [width].
Set<(int, int)> _dots(PrintRaster raster, int width) {
  final dots = <(int, int)>{};
  var top = 0;
  for (final band in raster.bands) {
    final columns = band.sublist(5, band.length - 1);
    for (var x = 0; x < width; x++) {
      for (var b = 0; b < 3; b++) {
        final packed = columns[x * 3 + b];
        for (var bit = 0; bit < 8; bit++) {
          if (packed & (0x80 >> bit) != 0) dots.add((x, top + b * 8 + bit));
        }
      }
    }
    top += 24;
  }
  return dots;
}

const _doc = PrintDocument([
  PrintText(
    'Money Receipt',
    scale: PrintTextScale.xlarge,
    bold: true,
    align: PrintAlign.center,
  ),
  PrintSpacer(8),
  PrintBox([
    PrintKeyValue('Customer', 'MD. SODRUL AMIN'),
    PrintKeyValue(
      'Token',
      '1234_5678_9012_3456_7890',
      emphasis: PrintEmphasis(),
    ),
    PrintKeyValue('বিল', '২৪৮.০০ টাকা'),
  ], dividerFraction: 0.5),
  PrintRule(style: PrintRuleStyle.dashed),
  PrintRuler(),
  PrintImage(PrintAssetImage('x.png'), heightDots: 40),
  PrintText('END', align: PrintAlign.center),
]);

void main() {
  testWidgets('renders ESC * stripes at the line width with black somewhere', (
    tester,
  ) async {
    final raster = await tester.runAsync(
      () => PrintRasterizer(
        profile: PrinterProfile.mm58,
        resolveImage: _square,
      ).render(_doc),
    );
    expect(raster, isNotNull);
    expect(raster!.rows, greaterThan(200));
    expect(raster.bands.length, (raster.rows + 23) ~/ 24);
    for (final band in raster.bands) {
      expect(band.sublist(0, 5), [0x1B, 0x2A, 33, 384 & 0xFF, 384 >> 8]);
      expect(band.length, 5 + 384 * 3 + 1);
    }
    final ink = raster.bands.fold<int>(
      0,
      (n, b) => n + b.sublist(5, b.length - 1).where((x) => x != 0).length,
    );
    expect(ink, greaterThan(500));
  });

  testWidgets('slices do not change the output', (tester) async {
    final whole = await tester.runAsync(
      () => PrintRasterizer(
        profile: PrinterProfile.mm58,
        resolveImage: _square,
        sliceRows: 4800,
      ).render(_doc),
    );
    final sliced = await tester.runAsync(
      () => PrintRasterizer(
        profile: PrinterProfile.mm58,
        resolveImage: _square,
        sliceRows: 48,
      ).render(_doc),
    );
    expect(sliced!.rows, whole!.rows);
    expect(sliced.bands.length, whole.bands.length);
    for (var i = 0; i < whole.bands.length; i++) {
      expect(sliced.bands[i], orderedEquals(whole.bands[i]), reason: 'band $i');
    }
  });

  testWidgets('GS v 0 profile emits banded commands at 80 mm', (tester) async {
    final profile = PrinterProfile.mm80.copyWith(
      rasterMode: PrinterRasterMode.gsV0Banded,
    );
    final raster = await tester.runAsync(
      () =>
          PrintRasterizer(profile: profile, resolveImage: _square).render(_doc),
    );
    expect(raster!.bands.first.sublist(0, 6), [0x1D, 0x76, 0x30, 0x00, 72, 0]);
    final rows = raster.bands.fold<int>(0, (n, b) => n + (b[6] | (b[7] << 8)));
    expect(rows, raster.rows);
  });

  testWidgets('an empty document renders nothing', (tester) async {
    final raster = await tester.runAsync(
      () => PrintRasterizer(
        profile: PrinterProfile.mm58,
      ).render(const PrintDocument([])),
    );
    expect(raster!.rows, 0);
    expect(raster.bands, isEmpty);
  });

  testWidgets(
    'an image row puts the left picture at the left edge and the right one at the right',
    (tester) async {
      const doc = PrintDocument([
        PrintImageRow(
          left: PrintAssetImage('l.png'),
          right: PrintAssetImage('r.png'),
          boxDots: 40,
          sidePadDots: 16,
        ),
      ]);
      final raster = await tester.runAsync(
        () => PrintRasterizer(
          profile: PrinterProfile.mm58,
          resolveImage: _square,
        ).render(doc),
      );
      final dots = _dots(raster!, 384);
      expect(raster.rows, 40);
      expect(dots.contains((16, 0)), isTrue);
      expect(dots.contains((55, 39)), isTrue);
      expect(dots.contains((384 - 16 - 40, 0)), isTrue);
      expect(dots.contains((367, 39)), isTrue);
      // Nothing between the two boxes.
      expect(dots.any((d) => d.$1 > 56 && d.$1 < 384 - 56), isFalse);
    },
  );

  testWidgets('a picture is binarised at its own threshold, not the text one', (
    tester,
  ) async {
    const kept = PrintDocument([
      PrintImage(PrintAssetImage('g.png'), heightDots: 40),
    ]);
    const dropped = PrintDocument([
      PrintImage(PrintAssetImage('g.png'), heightDots: 40, threshold: 160),
    ]);
    final a = await tester.runAsync(
      () => PrintRasterizer(
        profile: PrinterProfile.mm58,
        resolveImage: _grey,
      ).render(kept),
    );
    final b = await tester.runAsync(
      () => PrintRasterizer(
        profile: PrinterProfile.mm58,
        resolveImage: _grey,
      ).render(dropped),
    );
    expect(_dots(a!, 384).length, 40 * 40);
    expect(_dots(b!, 384), isEmpty);
  });

  testWidgets('a right-aligned value hugs the right edge', (tester) async {
    const doc = PrintDocument([
      PrintKeyValue('A', 'B', valueAlign: PrintAlign.right),
    ]);
    final raster = await tester.runAsync(
      () => PrintRasterizer(profile: PrinterProfile.mm58).render(doc),
    );
    final dots = _dots(raster!, 384);
    final maxX = dots.map((d) => d.$1).reduce((a, b) => a > b ? a : b);
    final minX = dots.map((d) => d.$1).reduce((a, b) => a < b ? a : b);
    expect(maxX, greaterThan(370));
    expect(minX, lessThan(16));
  });

  testWidgets(
    'a short pair shares one line; a long value drops beneath its label',
    (tester) async {
      Future<int> rowsOf(PrintDocument doc) async {
        final raster = await tester.runAsync(
          () => PrintRasterizer(profile: PrinterProfile.mm58).render(doc),
        );
        return raster!.rows;
      }

      // The test font draws every glyph as a 22-dot square, so widths are
      // character counts × 22 on a 384-dot line.
      final one = await rowsOf(
        const PrintDocument([
          PrintKeyValue('No', '12', valueAlign: PrintAlign.right),
        ]),
      );
      final two = await rowsOf(
        const PrintDocument([
          PrintKeyValue('Customer Name', '12345', valueAlign: PrintAlign.right),
        ]),
      );
      final many = await rowsOf(
        const PrintDocument([
          PrintKeyValue(
            'Customer Name',
            '12345678901234567890',
            valueAlign: PrintAlign.right,
          ),
        ]),
      );
      // One text line is about 28 dots at 58 mm; two lines about twice that.
      expect(one, lessThan(40));
      expect(two, greaterThan(one));
      expect(two, lessThan(one * 2 + 8));
      expect(many, greaterThan(two));
    },
  );

  testWidgets(
    'an unbreakable long value wraps on the full width, not a half column',
    (tester) async {
      Future<PrintRaster> render(String value) async => (await tester.runAsync(
        () => PrintRasterizer(profile: PrinterProfile.mm58).render(
          PrintDocument([
            PrintKeyValue('Token', value, valueAlign: PrintAlign.right),
          ]),
        ),
      ))!;
      // 30 squares of 22 dots: two full-width lines, four half-width ones.
      final spaced = await render('12345 67890 12345 67890 12345 6789');
      final joined = await render('12345_67890_12345_67890_12345_6789');
      expect(joined.rows, spaced.rows);
      final dots = _dots(joined, 384);
      // Value ink reaches the left half of the paper below the label line.
      expect(dots.any((d) => d.$2 > 40 && d.$1 < 100), isTrue);
    },
  );
}
