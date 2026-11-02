import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/widgets.dart';

/// The only seam to Firebase Analytics/Crashlytics. Both fields stay null until
/// main() sets them (tests, early boot), so every call is then a silent no-op.
/// Never pass phone numbers, PINs, account numbers, names, trxIds or server text.
class Telemetry {
  static FirebaseAnalytics? analytics;
  static FirebaseCrashlytics? crashlytics;

  // Route names carry query params with mobile numbers and PINs
  // (RouteHelper.getSignInRoute ?mobile=, getRegSuccessScreenRoute &userPin=).
  static String? screenName(RouteSettings s) => s.name?.split('?').first;

  static void paymentStart(String type) => _fire(
    analytics?.logEvent(name: 'payment_start', parameters: {'trns_type': type}),
  );

  static void paymentResult(
    String type, {
    required bool success,
    double? amount,
  }) => _fire(
    analytics?.logEvent(
      name: success ? 'payment_success' : 'payment_failure',
      parameters: {
        'trns_type': type,
        if (amount != null) 'value': amount,
        'currency': 'BDT',
      },
    ),
  );

  static void login() => _fire(analytics?.logLogin(loginMethod: 'pin'));

  static void logout() => _fire(analytics?.logEvent(name: 'logout'));

  /// [action] is 'print' or 'share'.
  static void receipt(String action) =>
      _fire(analytics?.logEvent(name: 'receipt_$action'));

  // FormatException.toString() embeds the parsed input (e.g. a server body).
  static Object scrub(Object e) => e is FormatException ? e.runtimeType : e;

  static void nonFatal(Object error, StackTrace stack, String reason) =>
      _fire(crashlytics?.recordError(error, stack, reason: reason));

  // A rejected Firebase future must not reach PlatformDispatcher.onError, which
  // would record it as a fatal crash.
  static void _fire(Future<void>? f) => unawaited(f?.catchError((_) {}));
}
