import 'dart:developer' as developer;

import 'package:agentapp/receipt_kit/core/kit_logger.dart';
import 'package:agentapp/services/telemetry.dart';

/// Sends the print module's warnings and errors to the developer log. The
/// module passes only messages and exception objects, never receipt data, so
/// errors are also safe to forward to Crashlytics as non-fatals.
class AgentKitLogger implements KitLogger {
  const AgentKitLogger();

  static const _name = 'ReceiptKit';

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) =>
      developer.log(
        message,
        name: _name,
        level: 900,
        error: error,
        stackTrace: stackTrace,
      );

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    developer.log(
      message,
      name: _name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
    Telemetry.nonFatal(
      error?.runtimeType ?? message,
      stackTrace ?? StackTrace.current,
      'ReceiptKit: $message',
    );
  }
}
