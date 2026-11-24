import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:agentapp/receipt_kit/receipt/app_receipt_ports.dart';
import 'package:agentapp/receipt_kit/receipt/app_receipt_strings.dart';
import 'package:agentapp/receipt_kit/receipt/receipt_dialog_cubit.dart';

const _strings = ReceiptStrings(
  close: 'close',
  save: 'save',
  share: 'share',
  print: 'print',
  savedToGallery: 'saved',
  saveFailed: 'saveFailed',
  shareFailed: 'shareFailed',
  permissionDenied: 'permissionDenied',
  notEnoughStorage: 'notEnoughStorage',
  openSettings: 'openSettings',
  genericError: 'genericError',
  retry: 'retry',
);

final _png = Uint8List.fromList([1, 2, 3]);

class _Recorder {
  final saves = <(Uint8List, String)>[];
  final shares = <(Uint8List, String, String?, Rect?)>[];
  final messages = <(String, ReceiptMessageKind, String?)>[];
  var settingsOpened = 0;
  var printed = 0;
  var captures = 0;
  Completer<Uint8List?>? captureGate;
  ReceiptExportOutcome saveOutcome = ReceiptExportOutcome.success;
  ReceiptExportOutcome shareOutcome = ReceiptExportOutcome.success;
  Uint8List? captured;
  Object? captureError;
  Object? portError;

  _Recorder() : captured = _png;

  Future<Uint8List?> capture() {
    captures++;
    final error = captureError;
    if (error != null) {
      captureError = null;
      return Future.error(error);
    }
    final gate = captureGate;
    return gate == null ? Future.value(captured) : gate.future;
  }

  ReceiptPorts get ports => ReceiptPorts(
    saveImage: (png, {required fileName}) async {
      if (portError != null) throw portError!;
      saves.add((png, fileName));
      return saveOutcome;
    },
    shareImage: (png, {required fileName, text, origin}) async {
      if (portError != null) throw portError!;
      shares.add((png, fileName, text, origin));
      return shareOutcome;
    },
    showMessage: (message, {required kind, actionLabel, onAction}) {
      messages.add((message, kind, actionLabel));
      if (onAction != null && actionLabel != null) onAction();
    },
    openSettings: () async => settingsOpened++,
    haptic: () async {},
  );

  ReceiptDialogCubit cubit({String? shareText}) => ReceiptDialogCubit(
    capture: capture,
    ports: ports,
    strings: _strings,
    fileNameBase: 'TAP_Receipt_TRX1',
    shareText: shareText,
    onPrint: () => printed++,
    clock: () => DateTime(2026, 10, 7, 9, 5, 3),
  );
}

void main() {
  test('file name is base + yyyyMMdd_HHmmss', () {
    expect(
      ReceiptDialogCubit.formatStamp(DateTime(2026, 10, 7, 9, 5, 3)),
      '20261007_090503',
    );
  });

  test('save captures once, saves, reports success', () async {
    final r = _Recorder();
    final cubit = r.cubit();

    await cubit.save();

    expect(r.captures, 1);
    expect(r.saves, [(_png, 'TAP_Receipt_TRX1_20261007_090503')]);
    expect(r.messages, [('saved', ReceiptMessageKind.success, null)]);
    expect(cubit.state.png, _png);
    expect(cubit.state.isBusy, isFalse);
    await cubit.close();
  });

  test('share reuses the capture and passes text and origin', () async {
    final r = _Recorder();
    final cubit = r.cubit(shareText: 'caption');

    await cubit.save();
    await cubit.share(origin: const Rect.fromLTWH(1, 2, 3, 4));

    expect(r.captures, 1);
    expect(r.shares, [
      (
        _png,
        'TAP_Receipt_TRX1_20261007_090503',
        'caption',
        const Rect.fromLTWH(1, 2, 3, 4),
      ),
    ]);
    // A successful share says nothing.
    expect(r.messages.length, 1);
    await cubit.close();
  });

  test('two taps during a capture share one in-flight capture', () async {
    final r = _Recorder()..captureGate = Completer<Uint8List?>();
    final cubit = r.cubit();

    final first = cubit.save();
    final second = cubit.share();
    expect(cubit.state.busy, ReceiptAction.save);

    r.captureGate!.complete(_png);
    await Future.wait([first, second]);

    expect(r.captures, 1);
    expect(r.saves.length, 1);
    // The second tap was dropped: busy guard.
    expect(r.shares, isEmpty);
    await cubit.close();
  });

  test(
    'a failed capture reports the action failure and does not save',
    () async {
      final r = _Recorder()..captured = null;
      final cubit = r.cubit();

      await cubit.save();

      expect(r.saves, isEmpty);
      expect(r.messages, [('saveFailed', ReceiptMessageKind.failure, null)]);
      expect(cubit.state.isBusy, isFalse);
      await cubit.close();
    },
  );

  test(
    'a thrown capture reports failure and the next save recaptures',
    () async {
      final r = _Recorder()..captureError = StateError('boom');
      final cubit = r.cubit();

      await cubit.save();

      expect(r.messages, [('saveFailed', ReceiptMessageKind.failure, null)]);
      expect(cubit.state.busy, isNull);

      await cubit.save();

      expect(r.captures, 2);
      expect(r.saves.length, 1);
      expect(r.messages.last, ('saved', ReceiptMessageKind.success, null));
      await cubit.close();
    },
  );

  test(
    'a throwing save or share port reports failure and clears busy',
    () async {
      final r = _Recorder()..portError = StateError('boom');
      final cubit = r.cubit();

      await cubit.save();
      expect(r.messages.last, ('saveFailed', ReceiptMessageKind.failure, null));
      expect(cubit.state.busy, isNull);

      await cubit.share();
      expect(r.messages.last, (
        'shareFailed',
        ReceiptMessageKind.failure,
        null,
      ));
      expect(cubit.state.busy, isNull);
      await cubit.close();
    },
  );

  test('permission denied offers Settings', () async {
    final r = _Recorder()..saveOutcome = ReceiptExportOutcome.permissionDenied;
    final cubit = r.cubit();

    await cubit.save();

    expect(r.messages, [
      ('permissionDenied', ReceiptMessageKind.warning, 'openSettings'),
    ]);
    expect(r.settingsOpened, 1);
    await cubit.close();
  });

  test('storage and generic failures are reported', () async {
    final r = _Recorder()..saveOutcome = ReceiptExportOutcome.notEnoughStorage;
    final cubit = r.cubit();
    await cubit.save();
    expect(r.messages.last, (
      'notEnoughStorage',
      ReceiptMessageKind.failure,
      null,
    ));

    r.shareOutcome = ReceiptExportOutcome.failed;
    await cubit.share();
    expect(r.messages.last, ('shareFailed', ReceiptMessageKind.failure, null));
    await cubit.close();
  });

  test('print hands off, and is ignored while an export runs', () async {
    final r = _Recorder()..captureGate = Completer<Uint8List?>();
    final cubit = r.cubit();

    cubit.print();
    expect(r.printed, 1);

    final saving = cubit.save();
    cubit.print();
    expect(r.printed, 1);

    r.captureGate!.complete(_png);
    await saving;
    await cubit.close();
  });
}
