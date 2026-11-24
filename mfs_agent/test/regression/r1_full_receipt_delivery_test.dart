import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:agentapp/src/core/receipt/data/models/receipt_details_response_data_model.dart';
import 'package:agentapp/src/core/receipt/data/receipt_mapper.dart';
import 'package:agentapp/receipt_kit/core/printer/printer.dart';
import 'package:agentapp/receipt_kit/printer/print_job.dart';
import 'package:agentapp/receipt_kit/printer/print_job_bloc.dart';
import 'package:agentapp/receipt_kit/printer/print_job_event.dart';
import 'package:agentapp/receipt_kit/printer/print_job_state.dart';
import 'package:agentapp/receipt_kit/printer/render/print_rasterizer.dart';
import 'package:agentapp/receipt_kit/receipt/app_receipt_branding_config.dart';
import 'package:agentapp/receipt_kit/receipt_printing/default_receipt_print_template.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual_raster.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_printer_transport.dart';
import '../support/memory_printer_prefs.dart';
import 'r1_assertions.dart';

/// Agent branding, as in Task 4's dpdcpr_raster_test.
const _branding = ReceiptBrandingConfig(
  title: 'Money Receipt',
  footerText: 'This receipt has been generated electronically',
  ussdCode: '*733#',
  tapLogo: KitVisual.asset(path: 'assets/image/tap_logo_old.png', size: 56),
  paidStamp: KitVisual.asset(path: 'assets/image/paid_logo.png', size: 56),
);

const _strings = PrintTestPageStrings(
  title: 'T',
  appLabel: 'App',
  appName: 'TAP',
  printerLabel: 'Printer',
  profileLabel: 'Paper',
  rulerHint: 'ruler',
  sampleEnglish: 'en',
  sampleBangla: 'bn',
  tokenLabel: 'Token',
  end: 'END',
);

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

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final loader = FontLoader('Roboto');
    for (final w in ['Regular', 'Medium', 'Bold', 'Black']) {
      loader.addFont(rootBundle.load('assets/font/Roboto-$w.ttf'));
    }
    await loader.load();
  });

  for (final profile in [PrinterProfile.mm58, PrinterProfile.mm80]) {
    testWidgets('R1 new pipeline delivers the whole DPDCPR receipt '
        '(${profile.id})', (tester) async {
      final json =
          jsonDecode(
                File(
                  'test/fixtures/receipt/dpdcpr_receipt_download.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final data = toReceiptData(
        ReceiptDetailsResponseDataModel.fromJson(json),
      );
      final job = PrintJob(
        document: const DefaultReceiptPrintTemplate().build(data, _branding),
        profile: profile,
        label: 'r1',
      );

      PrintRaster? raster;
      late PrintJobBloc bloc;
      late RecordedJob recorded;
      // The bloc lives in the real zone: the rasterizer needs real async.
      await tester.runAsync(() async {
        final transport = FakePrinterTransport(
          speed: const Duration(milliseconds: 1),
          discoveryStep: const Duration(milliseconds: 5),
        );
        final prefs = MemoryPrinterPrefs();
        await prefs.rememberDevice(FakePrinterTransport.bonded.first);
        bloc = PrintJobBloc(
          transport: transport,
          prefs: prefs,
          render: rendererOver((job, profile) async {
            raster = await PrintRasterizer(
              profile: profile,
              fontFamily: 'Roboto',
              resolveImage: _resolve,
            ).render(job.document);
            return raster!.bands;
          }),
          testPageStrings: () => _strings,
        );

        bloc.add(PrintRequested(job));
        await bloc.stream
            .firstWhere(
              (s) =>
                  s is PrintDone ||
                  s is PrintFailed ||
                  s is PrintSelectingDevice,
            )
            .timeout(const Duration(seconds: 30));
        recorded = RecordedJob(
          calls: transport.callNames,
          writes: List.of(transport.writes),
        );
        await bloc.close();
        await transport.dispose();
      });

      expect(bloc.state, isA<PrintDone>());
      // (a) paced <= 512, (b) ESC 2 + >= 3 LF tail, (c) one connection.
      expectFullReceiptDelivery(recorded);

      // (d) every band reaches the printer and covers the measured height.
      final dots = profile.dotsPerLine;
      final bytes = recorded.writes.single.bytes;
      const frame = 5 + 5; // ESC @ ESC 3 n, ESC 2 LF LF LF
      final stripe = 5 + dots * 3 + 1;
      expect((bytes.length - frame) % stripe, 0);
      final stripes = (bytes.length - frame) ~/ stripe;
      expect(raster, isNotNull);
      expect(raster!.rows, greaterThan(0));
      expect(stripes, raster!.bands.length);
      expect(stripes * 24, greaterThanOrEqualTo(raster!.rows));
    });
  }
}
