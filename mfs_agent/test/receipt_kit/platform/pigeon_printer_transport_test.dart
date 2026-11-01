import 'package:agentapp/receipt_kit/core/printer/printer.dart';
import 'package:agentapp/receipt_kit/platform/pigeon/printer_api.g.dart';
import 'package:agentapp/receipt_kit/platform/pigeon_printer_transport.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements PrinterHostApi {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _MockApi api;
  late PigeonPrinterTransport transport;

  setUpAll(() => registerFallbackValue(Uint8List(0)));

  setUp(() {
    api = _MockApi();
    transport = PigeonPrinterTransport(api: api);
  });

  test('maps availability and devices', () async {
    when(
      api.getAvailability,
    ).thenAnswer((_) async => PrinterAvailabilityDto.ready);
    when(api.getBondedDevices).thenAnswer(
      (_) async => [
        PrinterDeviceDto(id: 'AA', name: 'MP58', bonded: true, rssi: -40),
      ],
    );

    expect(await transport.availability(), PrinterAvailability.ready);
    expect(await transport.bondedDevices(), [
      const PrinterDevice(id: 'AA', name: 'MP58', bonded: true, rssi: -40),
    ]);
  });

  test(
    'a PlatformException becomes a PrinterException with the code',
    () async {
      when(
        () => api.connect(any(), any()),
      ).thenThrow(PlatformException(code: 'connect-timeout', message: 'slow'));

      await expectLater(
        () => transport.connect('AA', const Duration(seconds: 1)),
        throwsA(
          isA<PrinterException>().having(
            (e) => e.failure,
            'failure',
            const PrinterFailure.connectTimeout(),
          ),
        ),
      );
    },
  );

  test('an unknown code keeps the platform message', () async {
    when(
      api.disconnect,
    ).thenThrow(PlatformException(code: 'weird', message: 'm'));
    await expectLater(
      transport.disconnect,
      throwsA(
        isA<PrinterException>().having(
          (e) => e.failure.message,
          'message',
          'm',
        ),
      ),
    );
  });

  test('a missing plugin is unsupported', () async {
    when(api.getAvailability).thenThrow(MissingPluginException());
    await expectLater(
      transport.availability,
      throwsA(
        isA<PrinterException>().having(
          (e) => e.failure,
          'failure',
          const PrinterFailure.unsupported(),
        ),
      ),
    );
  });

  test('write forwards the chunking parameters', () async {
    when(() => api.write(any(), any(), any())).thenAnswer((_) async {});
    final bytes = Uint8List.fromList([1, 2]);
    await transport.write(
      bytes,
      chunkSize: 512,
      chunkDelay: const Duration(milliseconds: 10),
    );
    verify(() => api.write(bytes, 512, 10)).called(1);
  });

  test('flutter api callbacks become events', () async {
    final events = <PrinterTransportEvent>[];
    final sub = transport.events.listen(events.add);

    transport
      ..onDeviceFound(PrinterDeviceDto(id: 'B', bonded: false))
      ..onDiscoveryFinished()
      ..onWriteProgress(5, 10)
      ..onConnectionStateChanged(
        PrinterConnectionStateDto.failed,
        'connect-failed',
      )
      ..onAdapterStateChanged(false);
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(events[0], const PrinterDeviceFound(PrinterDevice(id: 'B')));
    expect(events[1], isA<PrinterDiscoveryFinished>());
    expect((events[2] as PrinterWriteProgress).sent, 5);
    final changed = events[3] as PrinterConnectionChanged;
    expect(changed.state, PrinterConnectionState.failed);
    expect(changed.failure, const PrinterFailure.connectFailed());
    expect((events[4] as PrinterAdapterChanged).enabled, isFalse);
  });

  test('durations are sent as milliseconds', () async {
    when(() => api.startDiscovery(any())).thenAnswer((_) async {});
    when(() => api.connect(any(), any())).thenAnswer((_) async {});
    await transport.startDiscovery(const Duration(seconds: 12));
    await transport.connect('AA', const Duration(milliseconds: 2500));
    verify(() => api.startDiscovery(12000)).called(1);
    verify(() => api.connect('AA', 2500)).called(1);
  });

  test('the connection event without an error code has no failure', () async {
    final events = <PrinterTransportEvent>[];
    final sub = transport.events.listen(events.add);
    transport.onConnectionStateChanged(
      PrinterConnectionStateDto.connected,
      null,
    );
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    final changed = events.single as PrinterConnectionChanged;
    expect(changed.state, PrinterConnectionState.connected);
    expect(changed.failure, isNull);
  });
}
