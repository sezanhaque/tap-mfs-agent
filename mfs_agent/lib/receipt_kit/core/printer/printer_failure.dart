import 'package:equatable/equatable.dart';

/// Why a print step failed, so the UI can show an actionable message. Module
/// local on purpose: `shared/core` may not reach the app's `Failure`, and the
/// glue maps these to strings.
///
/// [code] is the stable string the native side sends; [fromCode] is the one
/// place it is decoded.
final class PrinterFailure extends Equatable {
  const PrinterFailure._(this.code, [this.message]);

  const PrinterFailure.unsupported() : this._(codeUnsupported);
  const PrinterFailure.permissionDenied() : this._(codePermissionDenied);
  const PrinterFailure.permissionPermanentlyDenied()
    : this._(codePermissionPermanentlyDenied);
  const PrinterFailure.bluetoothOff() : this._(codeBluetoothOff);
  const PrinterFailure.locationOff() : this._(codeLocationOff);
  const PrinterFailure.notFound() : this._(codeNotFound);
  const PrinterFailure.pairFailed() : this._(codePairFailed);
  const PrinterFailure.connectTimeout() : this._(codeConnectTimeout);
  const PrinterFailure.connectFailed() : this._(codeConnectFailed);
  const PrinterFailure.notConnected() : this._(codeNotConnected);
  const PrinterFailure.disconnected() : this._(codeDisconnected);
  const PrinterFailure.writeFailed() : this._(codeWriteFailed);
  const PrinterFailure.busy() : this._(codeBusy);
  const PrinterFailure.cancelled() : this._(codeCancelled);
  const PrinterFailure.renderFailed() : this._(codeRenderFailed);
  const PrinterFailure.unknown([String? message])
    : this._(codeUnknown, message);

  static const String codeUnsupported = 'unsupported';
  static const String codePermissionDenied = 'permission-denied';
  static const String codePermissionPermanentlyDenied =
      'permission-permanently-denied';
  static const String codeBluetoothOff = 'bluetooth-off';
  static const String codeLocationOff = 'location-off';
  static const String codeNotFound = 'not-found';
  static const String codePairFailed = 'pair-failed';
  static const String codeConnectTimeout = 'connect-timeout';
  static const String codeConnectFailed = 'connect-failed';
  static const String codeNotConnected = 'not-connected';
  static const String codeDisconnected = 'disconnected';
  static const String codeWriteFailed = 'write-failed';
  static const String codeBusy = 'busy';
  static const String codeCancelled = 'cancelled';
  static const String codeRenderFailed = 'render-failed';
  static const String codeUnknown = 'unknown';

  static const Set<String> _known = {
    codeUnsupported,
    codePermissionDenied,
    codePermissionPermanentlyDenied,
    codeBluetoothOff,
    codeLocationOff,
    codeNotFound,
    codePairFailed,
    codeConnectTimeout,
    codeConnectFailed,
    codeNotConnected,
    codeDisconnected,
    codeWriteFailed,
    codeBusy,
    codeCancelled,
    codeRenderFailed,
  };

  /// A native error code → failure; anything unknown keeps its message.
  factory PrinterFailure.fromCode(String? code, [String? message]) =>
      code != null && _known.contains(code)
      ? PrinterFailure._(code)
      : PrinterFailure._(codeUnknown, message ?? code);

  final String code;

  /// Only for [codeUnknown]: whatever the platform said.
  final String? message;

  /// Whether retrying the same job can succeed without the user changing
  /// anything on the phone (as opposed to a permission or radio problem).
  bool get isRetriable => switch (code) {
    codeConnectTimeout ||
    codeConnectFailed ||
    codeDisconnected ||
    codeWriteFailed ||
    codeNotConnected ||
    codeBusy ||
    codeUnknown => true,
    _ => false,
  };

  @override
  List<Object?> get props => [code, message];

  @override
  String toString() =>
      'PrinterFailure($code${message == null ? '' : ': $message'})';
}

/// Thrown by a [PrinterTransport] call; the bloc turns it into state.
final class PrinterException implements Exception {
  const PrinterException(this.failure);

  final PrinterFailure failure;

  @override
  String toString() => 'PrinterException($failure)';
}
