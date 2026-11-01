@Tags(<String>['legacy'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:agentapp/models/receipt_details/receipt_details_response_data_model.dart';
import 'package:agentapp/services/receipt_renderer.dart';
import 'package:agentapp/services/thermal_printer_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'r1_assertions.dart';

const String _fixture = 'test/fixtures/receipt/dpdcpr_receipt_download.json';

/// Runs the OLD pipeline (ThermalPrinterService -> print_bluetooth_thermal)
/// against a mocked plugin channel and returns what it sent. Bytes are recorded
/// exactly as Dart sent them: the real Android plugin additionally prepends one
/// '\n' to every writebytes payload, which is deliberately not simulated.
Future<({RecordedJob job, ReceiptDetailsResponseDataModel model})>
_runOldPipeline() async {
  final Map<String, dynamic> json =
      jsonDecode(File(_fixture).readAsStringSync()) as Map<String, dynamic>;
  final ReceiptDetailsResponseDataModel model =
      ReceiptDetailsResponseDataModel.fromJson(json);
  // Network logo fails in tests and yields null; the TAP asset logo still loads.
  final ReceiptData data = await ReceiptRenderer.fromResponse(model);

  final RecordedJob job = RecordedJob();
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  messenger.setMockMethodCallHandler(
    const MethodChannel('groons.web.app/print'),
    (MethodCall call) async {
      switch (call.method) {
        case 'bluetoothenabled':
        case 'connectionstatus':
          return true;
        case 'connect':
          job.calls.add('connect');
          return true;
        case 'disconnect':
          job.calls.add('disconnect');
          return true;
        case 'writebytes':
          job.calls.add('write');
          job.writes.add(
            RecordedWrite(Uint8List.fromList(List<int>.from(call.arguments))),
          );
          return true;
      }
      return null;
    },
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/permissions/methods'),
    (MethodCall call) async {
      if (call.method == 'requestPermissions') {
        return <int, int>{
          for (final int p in List<int>.from(call.arguments)) p: 1, // granted
        };
      }
      return null;
    },
  );

  final PrinterResult result = await ThermalPrinterService.printReceipt(
    macAddress: '00:11:22:33:44:55',
    data: data,
  );
  expect(result.ok, isTrue, reason: 'old pipeline should report success');
  return (job: job, model: model);
}

String _hex(Iterable<int> b) =>
    b.map((int v) => v.toRadixString(16).padLeft(2, '0')).join(' ');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('R1: old pipeline delivers the full receipt (EXPECTED RED)', () async {
    final r = await _runOldPipeline();
    expectFullReceiptDelivery(r.job);
  });

  test('evidence: old pipeline byte dump', () async {
    final String? out = Platform.environment['EVIDENCE_OUT'];
    if (out == null || out.isEmpty) return;
    Directory(out).createSync(recursive: true);

    final r = await _runOldPipeline();
    final List<int> all = <int>[for (final w in r.job.writes) ...w.bytes];
    final StringBuffer sb = StringBuffer()
      ..writeln('writebytes calls: ${r.job.writes.length}')
      ..writeln('write lengths: ${r.job.writes.map((w) => w.bytes.length).toList()}')
      ..writeln('total length: ${all.length}')
      ..writeln('last 16 bytes: ${_hex(all.skip(all.length - 16))}');

    // Sequentially walk ESC * 33 nL nH stripes (6-byte header, 3 bytes/column, LF).
    int i = 0;
    while (i + 4 < all.length &&
        !(all[i] == 0x1B && all[i + 1] == 0x2A && all[i + 2] == 33)) {
      i++;
    }
    final int bandStart = i;
    final List<List<int>> stripes = <List<int>>[];
    int width = 0;
    while (i + 5 < all.length &&
        all[i] == 0x1B &&
        all[i + 1] == 0x2A &&
        all[i + 2] == 33) {
      width = all[i + 3] | (all[i + 4] << 8);
      stripes.add(all.sublist(i + 5, i + 5 + width * 3));
      i += 5 + width * 3 + 1; // payload + trailing LF
    }
    final int bandEnd = i;
    sb
      ..writeln('logo band ESC * offsets: start=$bandStart end=$bandEnd')
      ..writeln('stripe count: ${stripes.length}')
      ..writeln('stripe width (nL nH): $width columns');

    // Text part: everything after the band, ESC sequences stripped.
    final List<String> lines = <String>[];
    final StringBuffer cur = StringBuffer();
    for (int k = bandEnd; k < all.length; k++) {
      final int b = all[k];
      if (b == 0x1B) {
        k += all[k + 1] == 0x40 ? 1 : 2; // ESC @ has no parameter
      } else if (b == 0x0A) {
        lines.add(cur.toString().trimRight());
        cur.clear();
      } else if (b >= 0x20 && b <= 0x7E) {
        cur.writeCharCode(b);
      }
    }
    if (cur.isNotEmpty) lines.add(cur.toString().trimRight());
    sb.writeln('--- decoded text lines ---');
    lines.forEach(sb.writeln);

    final String joined = lines.join('\n');
    final List<String> missing = <String>[];
    for (final s in r.model.billingData!) {
      for (final d in s.billDetails!) {
        if (!joined.contains(d.label!)) missing.add('label: ${d.label}');
        if (!joined.contains(d.value!)) missing.add('value: ${d.value}');
      }
    }
    sb.writeln('--- missing labels/values: ${missing.isEmpty ? 'none' : missing} ---');
    File('$out/agent_old.txt').writeAsStringSync(sb.toString());

    if (stripes.isNotEmpty) {
      final img.Image png = img.Image(
        width: width,
        height: stripes.length * 24,
        numChannels: 1,
        format: img.Format.uint1,
      );
      for (int s = 0; s < stripes.length; s++) {
        for (int x = 0; x < width; x++) {
          for (int y = 0; y < 24; y++) {
            final bool black = stripes[s][x * 3 + (y ~/ 8)] & (0x80 >> (y % 8)) != 0;
            png.setPixelR(x, s * 24 + y, black ? 0 : 1);
          }
        }
      }
      File('$out/agent_old_logo_band.png').writeAsBytesSync(img.encodePng(png));
    }
  });
}
