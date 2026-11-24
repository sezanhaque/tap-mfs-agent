import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:flutter_test/flutter_test.dart';

const _receipt = GenericReceipt(
  title: 'Cash Out',
  rows: [],
  txIdLabel: 'Transaction ID',
  txId: 'TRX1',
);

final _png = Uint8List.fromList([1, 2, 3]);
const _origin = Rect.fromLTWH(1, 2, 3, 4);

class _Recorder {
  final shares = <(Uint8List, String, String?, Rect?)>[];
  final messages = <(String, ReceiptMessageKind)>[];
  var captures = 0;
  GenericReceipt? captured;
  Completer<Uint8List?>? captureGate;
  Uint8List? png = _png;
  Object? captureError;
  ReceiptExportOutcome outcome = ReceiptExportOutcome.success;

  Future<Uint8List?> capture(GenericReceipt receipt) {
    captures++;
    captured = receipt;
    final error = captureError;
    if (error != null) return Future.error(error);
    return captureGate?.future ?? Future.value(png);
  }

  ReceiptPorts get ports => ReceiptPorts(
    saveImage: (_, {required fileName}) async => ReceiptExportOutcome.success,
    shareImage: (png, {required fileName, text, origin}) async {
      shares.add((png, fileName, text, origin));
      return outcome;
    },
    showMessage: (message, {required kind, actionLabel, onAction}) =>
        messages.add((message, kind)),
    openSettings: () async {},
    haptic: () async {},
  );

  GenericReceiptShareBloc bloc() => GenericReceiptShareBloc(
    capture: capture,
    ports: ports,
    failedMessage: () => 'failed',
    clock: () => DateTime(2026, 10, 7, 9, 5, 3),
  );
}

GenericReceiptShareRequested _request({String base = 'TAP_TRX1'}) =>
    GenericReceiptShareRequested(
      receipt: _receipt,
      fileNameBase: base,
      text: 'hello',
      origin: _origin,
    );

/// Lets the bloc's queued events and futures run.
Future<void> _settle() => pumpEventQueue();

void main() {
  late _Recorder r;
  setUp(() => r = _Recorder());

  test(
    'shares the capture with the stamped file name, text and origin',
    () async {
      final bloc = r.bloc()..add(_request());
      await _settle();

      expect(r.captured, _receipt);
      expect(r.shares, [(_png, 'TAP_TRX1_20261007_090503', 'hello', _origin)]);
      expect(r.messages, isEmpty);
      expect(bloc.state.busy, isFalse);
      await bloc.close();
    },
  );

  test('replaces characters a file name cannot hold', () async {
    final bloc = r.bloc()..add(_request(base: 'TAP/TRX 1:a.b-c_d'));
    await _settle();

    expect(r.shares.single.$2, 'TAP_TRX_1_a_b-c_d_20261007_090503');
    await bloc.close();
  });

  test('busy while sharing; a second request meanwhile is dropped', () async {
    r.captureGate = Completer();
    final bloc = r.bloc()
      ..add(_request())
      ..add(_request());
    await _settle();
    expect(bloc.state.busy, isTrue);
    expect(r.captures, 1);

    r.captureGate!.complete(_png);
    await _settle();
    expect(r.shares, hasLength(1));
    expect(bloc.state.busy, isFalse);
    await bloc.close();
  });

  group('a failure shows the message and clears busy', () {
    test('null capture', () async {
      r.png = null;
      final bloc = r.bloc()..add(_request());
      await _settle();

      expect(r.shares, isEmpty);
      expect(r.messages, [('failed', ReceiptMessageKind.failure)]);
      expect(bloc.state.busy, isFalse);
      await bloc.close();
    });

    test('throwing capture', () async {
      r.captureError = StateError('boom');
      final bloc = r.bloc()..add(_request());
      await _settle();

      expect(r.messages, [('failed', ReceiptMessageKind.failure)]);
      expect(bloc.state.busy, isFalse);
      await bloc.close();
    });

    for (final outcome in [
      ReceiptExportOutcome.failed,
      ReceiptExportOutcome.permissionDenied,
      ReceiptExportOutcome.notEnoughStorage,
    ]) {
      test('share outcome $outcome', () async {
        r.outcome = outcome;
        final bloc = r.bloc()..add(_request());
        await _settle();

        expect(r.messages, [('failed', ReceiptMessageKind.failure)]);
        expect(bloc.state.busy, isFalse);
        await bloc.close();
      });
    }

    test('and the next request shares again', () async {
      r.png = null;
      final bloc = r.bloc()..add(_request());
      await _settle();
      r.png = _png;
      bloc.add(_request());
      await _settle();

      expect(r.shares, hasLength(1));
      await bloc.close();
    });
  });

  test('closing mid-share neither throws nor shows a late message', () async {
    r.captureGate = Completer();
    final bloc = r.bloc()..add(_request());
    await _settle();
    final closed = bloc.close();

    r.captureGate!.complete(null);
    await closed;
    await _settle();

    expect(r.messages, isEmpty);
  });
}
