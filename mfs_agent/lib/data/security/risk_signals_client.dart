import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../util/app_constants.dart';

/// Fetches the `X-Risk-Signals` header JSON from the native `RiskSignalStore`
/// over the `secure_transport` MethodChannel.
///
/// The Flutter analog of the Customer App's OkHttp header interceptor: the
/// signal store lives in Kotlin (every writer is native — pin check, TapCodec
/// loader, accessibility scan, overlay guard, installer probe), so Dart only
/// reads the assembled JSON per request.
///
/// Keeps the last successful value as a fallback so a transient channel
/// failure degrades to slightly-stale signals instead of a missing header.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class RiskSignalsClient {
  static const MethodChannel _channel =
      MethodChannel('${AppConstants.APP_PACKAGE_NAME}/secure_transport');

  String? _lastKnown;

  /// Header JSON, or null when unavailable (non-Android, or first fetch failed).
  Future<String?> headerJson() async {
    if (kIsWeb || !Platform.isAndroid) return null;
    try {
      _lastKnown = await _channel
          .invokeMethod<String>('getRiskSignalsHeader')
          .timeout(const Duration(milliseconds: 250));
    } catch (e) {
      if (kDebugMode) {
        print('====> RiskSignals fetch failed, using last known: $e');
      }
    }
    return _lastKnown;
  }
}
