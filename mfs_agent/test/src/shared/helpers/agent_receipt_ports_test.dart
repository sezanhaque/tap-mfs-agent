import 'dart:io';

import 'package:agentapp/src/shared/helpers/agent_receipt_ports.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

final _png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);

GalException _gal(GalExceptionType type) => GalException(
  type: type,
  platformException: PlatformException(code: type.code),
  stackTrace: StackTrace.empty,
);

void main() {
  late Directory temp;
  late List<(String, String?)> saved;
  late List<String> opened;
  Object? putError;
  var access = true;
  var grant = true;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('receipt_ports_');
    saved = [];
    opened = [];
    putError = null;
    access = true;
    grant = true;
  });

  tearDown(() => temp.deleteSync(recursive: true));

  ReceiptPorts ports({Future<ShareResult> Function(ShareParams)? share}) =>
      agentReceiptPorts(
        tempDir: () async => temp,
        hasAccess: () async => access,
        requestAccess: () async => grant,
        putImage: (path, {album}) async {
          if (putError != null) throw putError!;
          saved.add((path, album));
        },
        openImage: (path) async => opened.add(path),
        share: share,
      );

  group('saveImage', () {
    test('writes into image_exports, clears earlier files, saves to the TAP '
        'album and opens the picture', () async {
      final folder = Directory('${temp.path}/$agentReceiptExportsFolder')
        ..createSync();
      File('${folder.path}/old.png').writeAsBytesSync([1]);

      final outcome = await ports().saveImage(_png, fileName: 'TAP_Receipt_1');

      expect(outcome, ReceiptExportOutcome.success);
      final path = '${folder.path}/TAP_Receipt_1.png';
      expect(folder.listSync().map((e) => e.path), [path]);
      expect(File(path).readAsBytesSync(), _png);
      expect(saved, [(path, 'TAP')]);
      expect(opened, [path]);
    });

    test('refused access is permissionDenied and writes nothing', () async {
      access = false;
      grant = false;
      final outcome = await ports().saveImage(_png, fileName: 'x');
      expect(outcome, ReceiptExportOutcome.permissionDenied);
      expect(saved, isEmpty);
    });

    test('access granted on request saves', () async {
      access = false;
      final outcome = await ports().saveImage(_png, fileName: 'x');
      expect(outcome, ReceiptExportOutcome.success);
    });

    for (final (type, expected) in [
      (GalExceptionType.permissionDenied, ReceiptExportOutcome.permissionDenied),
      (GalExceptionType.notEnoughSpace, ReceiptExportOutcome.notEnoughStorage),
      (GalExceptionType.notSupportedFormat, ReceiptExportOutcome.failed),
      (GalExceptionType.unexpected, ReceiptExportOutcome.failed),
    ]) {
      test('GalException $type -> $expected', () async {
        putError = _gal(type);
        expect(await ports().saveImage(_png, fileName: 'x'), expected);
        expect(opened, isEmpty);
      });
    }

    test('any other error is failed', () async {
      putError = StateError('boom');
      expect(
        await ports().saveImage(_png, fileName: 'x'),
        ReceiptExportOutcome.failed,
      );
    });
  });

  group('shareImage', () {
    test('shares the PNG under its name with the text', () async {
      ShareParams? sent;
      final outcome = await ports(
        share: (params) async {
          sent = params;
          return const ShareResult('', ShareResultStatus.success);
        },
      ).shareImage(_png, fileName: 'TAP_Receipt_1', text: 'TAP_Receipt_1');

      expect(outcome, ReceiptExportOutcome.success);
      expect(sent!.text, 'TAP_Receipt_1');
      expect(sent!.fileNameOverrides, ['TAP_Receipt_1.png']);
      expect(sent!.files!.single.mimeType, 'image/png');
      expect(await sent!.files!.single.readAsBytes(), _png);
    });

    test('a share error is failed', () async {
      final outcome = await ports(
        share: (_) async => throw StateError('boom'),
      ).shareImage(_png, fileName: 'x');
      expect(outcome, ReceiptExportOutcome.failed);
    });
  });
}
