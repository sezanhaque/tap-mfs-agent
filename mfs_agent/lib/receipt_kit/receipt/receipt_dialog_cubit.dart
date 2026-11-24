import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_receipt_ports.dart';
import 'app_receipt_strings.dart';

/// Which action bar button is running.
enum ReceiptAction { save, share, print }

final class ReceiptDialogState extends Equatable {
  const ReceiptDialogState({this.busy, this.png});

  /// The action in flight; buttons are disabled while non-null.
  final ReceiptAction? busy;

  /// The one capture, reused by Save and Share. Dropped with the cubit.
  final Uint8List? png;

  bool get isBusy => busy != null;

  ReceiptDialogState copyWith({
    ReceiptAction? Function()? busy,
    Uint8List? Function()? png,
  }) => ReceiptDialogState(
    busy: busy == null ? this.busy : busy(),
    png: png == null ? this.png : png(),
  );

  @override
  List<Object?> get props => [busy, png];
}

/// Save and Share for one open receipt dialog.
///
/// Owns the single PNG capture: the first action captures, the second reuses
/// the bytes, and two taps during a capture share one in-flight future (edge
/// case 14). The capture itself is injected — the widget knows the
/// `RepaintBoundary`, the cubit does not — as is the clock, for the file name.
///
/// File names follow `TAP_Receipt_{transactionId}_{yyyyMMdd_HHmmss}` (§5.2):
/// [fileNameBase] is the caller's `TAP_Receipt_{transactionId}`;
/// the timestamp is appended here, so a second save gets a distinct name (edge case 11).
class ReceiptDialogCubit extends Cubit<ReceiptDialogState> {
  ReceiptDialogCubit({
    required Future<Uint8List?> Function() capture,
    required ReceiptPorts ports,
    required ReceiptStrings strings,
    required String fileNameBase,
    String? shareText,
    void Function()? onPrint,
    DateTime Function()? clock,
  }) : _capture = capture,
       _ports = ports,
       _strings = strings,
       _fileNameBase = fileNameBase,
       _shareText = shareText,
       _onPrint = onPrint,
       _clock = clock ?? DateTime.now,
       super(const ReceiptDialogState());

  final Future<Uint8List?> Function() _capture;
  final ReceiptPorts _ports;
  final ReceiptStrings _strings;
  final String _fileNameBase;
  final String? _shareText;
  final void Function()? _onPrint;
  final DateTime Function() _clock;

  Future<Uint8List?>? _inFlight;

  Future<void> save() => _run(ReceiptAction.save, (png) async {
    final outcome = await _ports.saveImage(png, fileName: _fileName());
    _report(
      outcome,
      failed: _strings.saveFailed,
      success: _strings.savedToGallery,
    );
  });

  Future<void> share({Rect? origin}) => _run(ReceiptAction.share, (png) async {
    final outcome = await _ports.shareImage(
      png,
      fileName: _fileName(),
      text: _shareText,
      origin: origin,
    );
    // A dismissed sheet is a success with nothing to say.
    _report(outcome, failed: _strings.shareFailed, success: null);
  });

  /// Hands off to the printer glue. Not an export, so no capture and no busy
  /// state of its own: the print flow owns its own progress UI.
  void print() {
    if (state.isBusy) return;
    _onPrint?.call();
  }

  Future<void> _run(
    ReceiptAction action,
    Future<void> Function(Uint8List png) body,
  ) async {
    if (state.isBusy) return;
    emit(state.copyWith(busy: () => action));
    final failed = action == ReceiptAction.save
        ? _strings.saveFailed
        : _strings.shareFailed;
    try {
      // A thrown capture is a null capture.
      final png = await _png().catchError((_) => null);
      if (isClosed) return;
      if (png == null) {
        _ports.showMessage(failed, kind: ReceiptMessageKind.failure);
        return;
      }
      await body(png);
    } catch (_) {
      if (isClosed) return;
      _ports.showMessage(failed, kind: ReceiptMessageKind.failure);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: () => null));
    }
  }

  Future<Uint8List?> _png() {
    final cached = state.png;
    if (cached != null) return Future.value(cached);
    return _inFlight ??= _capture().whenComplete(() => _inFlight = null).then((
      png,
    ) {
      if (png != null && !isClosed) emit(state.copyWith(png: () => png));
      return png;
    });
  }

  void _report(
    ReceiptExportOutcome outcome, {
    required String failed,
    required String? success,
  }) {
    if (isClosed) return;
    switch (outcome) {
      case ReceiptExportOutcome.success:
        if (success != null) {
          _ports.showMessage(success, kind: ReceiptMessageKind.success);
        }
      case ReceiptExportOutcome.permissionDenied:
        _ports.showMessage(
          _strings.permissionDenied,
          kind: ReceiptMessageKind.warning,
          actionLabel: _strings.openSettings,
          onAction: _ports.openSettings,
        );
      case ReceiptExportOutcome.notEnoughStorage:
        _ports.showMessage(
          _strings.notEnoughStorage,
          kind: ReceiptMessageKind.failure,
        );
      case ReceiptExportOutcome.failed:
        _ports.showMessage(failed, kind: ReceiptMessageKind.failure);
    }
  }

  String _fileName() => '${_fileNameBase}_${formatStamp(_clock())}';

  /// `yyyyMMdd_HHmmss`, without intl.
  static String formatStamp(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${t.year}${two(t.month)}${two(t.day)}_'
        '${two(t.hour)}${two(t.minute)}${two(t.second)}';
  }
}
