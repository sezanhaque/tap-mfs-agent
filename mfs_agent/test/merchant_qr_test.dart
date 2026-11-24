import 'dart:async';

import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/data/repository/trns_repo.dart';
import 'package:agentapp/view/screens/home/qr_reader_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockRepo extends Mock implements TrnsRepo {}

class _MockPrefs extends Mock implements SharedPreferences {}

class _FakeScanner extends MobileScannerPlatform {
  _FakeScanner({this.startError});

  final MobileScannerErrorCode? startError;
  final barcodes = StreamController<BarcodeCapture?>.broadcast();

  @override
  Stream<BarcodeCapture?> get barcodesStream => barcodes.stream;
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Widget buildCameraView() => const SizedBox();
  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async {
    if (startError != null) {
      throw MobileScannerException(errorCode: startError!);
    }
    return const MobileScannerViewAttributes(
      cameraDirection: CameraFacing.back,
      currentTorchMode: TorchState.off,
      size: Size(100, 100),
      numberOfCameras: 1,
    );
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> updateScanWindow(Rect? window) async {}
  @override
  Future<void> dispose() async {}
}

const _link = 'https://api.tapbd.com/merchant/1';

void main() {
  setUp(Get.reset);

  test('isMerchantQrLink accepts only the TAP server', () {
    expect(isMerchantQrLink(_link), isTrue);
    for (final link in [
      'https://evil.com/?https://api.tapbd.com/',
      'https://api.tapbd.com@evil.com/https://api.tapbd.com/',
      'https://api.tapbd.com.evil.com/',
      'https://api.tapbd.com:8443/',
      'http://api.tapbd.com/',
      'plain text',
      'https://[',
      '',
    ]) {
      expect(isMerchantQrLink(link), isFalse, reason: link);
    }
  });

  group('fetchMerchant', () {
    Future<(bool, TrnsController)> fetch(
      WidgetTester tester,
      Future<http.Response> Function() respond,
    ) async {
      await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
      final controller = TrnsController(
        sharedPreferences: _MockPrefs(),
        trnsRepo: _MockRepo(),
      );
      final result = http.runWithClient(
        () => controller.fetchMerchant(link: _link),
        () => MockClient((_) => respond()),
      );
      await tester.pump(const Duration(seconds: 31));
      final fetched = await result;
      await tester.pumpAndSettle();
      return (fetched, controller);
    }

    testWidgets('fills the recipient on success', (tester) async {
      final (fetched, controller) = await fetch(
        tester,
        () async => http.Response(
          '{"accountNumber": 8801700000000, "accountName": "Shop"}',
          200,
        ),
      );
      expect(fetched, isTrue);
      expect(controller.recipientPhoneNumberController.text, '01700000000');
      expect(controller.merchantNameController.text, 'Shop');
      expect(controller.isLoading, isFalse);
    });

    final failures = <String, Future<http.Response> Function()>{
      'network error': () async => throw http.ClientException('offline'),
      'stalled network': () => Completer<http.Response>().future,
      'bad JSON': () async => http.Response('<html>', 200),
      'missing number': () async =>
          http.Response('{"accountName": "Shop"}', 200),
      'missing name': () async =>
          http.Response('{"accountNumber": 8801700000000}', 200),
      'server error': () async => http.Response('', 500),
    };
    failures.forEach((name, respond) {
      testWidgets('$name stops the spinner and shows the error', (
        tester,
      ) async {
        final (fetched, controller) = await fetch(tester, respond);
        expect(fetched, isFalse);
        expect(controller.isLoading, isFalse);
        expect(controller.recipientPhoneNumberController.text, isEmpty);
        expect(find.text('Please try again.'), findsOneWidget);
      });
    });
  });

  group('QrReaderScreen', () {
    Future<List<String?>> open(WidgetTester tester, _FakeScanner scanner) async {
      MobileScannerPlatform.instance = scanner;
      final results = <String?>[];
      await tester.pumpWidget(
        const GetMaterialApp(home: Scaffold(body: Text('home'))),
      );
      Get.to(() => const Scaffold(body: Text('input')));
      await tester.pumpAndSettle();
      Get.to<String>(const QrReaderScreen())!.then(results.add);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      return results;
    }

    testWidgets('two detections close only the scanner', (tester) async {
      final scanner = _FakeScanner();
      final results = await open(tester, scanner);
      const capture = BarcodeCapture(barcodes: [Barcode(rawValue: _link)]);

      scanner.barcodes
        ..add(capture)
        ..add(capture);
      await tester.pumpAndSettle();

      expect(results, [_link]);
      expect(find.text('input'), findsOneWidget);
    });

    testWidgets('a detection after back does not pop the screen below', (
      tester,
    ) async {
      final scanner = _FakeScanner();
      final results = await open(tester, scanner);

      Get.back();
      scanner.barcodes.add(
        const BarcodeCapture(barcodes: [Barcode(rawValue: _link)]),
      );
      await tester.pumpAndSettle();

      expect(results, [null]);
      expect(find.text('input'), findsOneWidget);
    });

    for (final (code, message) in [
      (MobileScannerErrorCode.permissionDenied, 'camera_permission_denied'),
      (MobileScannerErrorCode.unsupported, 'camera_unavailable'),
    ]) {
      testWidgets('$code closes the scanner with $message', (tester) async {
        final results = await open(tester, _FakeScanner(startError: code));
        // Finish the close transition while the snackbar is still up.
        for (int i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(results, [null]);
        expect(find.text('input'), findsOneWidget);
        expect(find.text(message), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 1));
      });
    }
  });
}
