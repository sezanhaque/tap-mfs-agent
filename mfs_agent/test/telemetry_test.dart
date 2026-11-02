import 'package:agentapp/services/telemetry.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAnalytics extends Mock implements FirebaseAnalytics {}

class _MockCrashlytics extends Mock implements FirebaseCrashlytics {}

void main() {
  late _MockAnalytics analytics;
  late _MockCrashlytics crashlytics;

  setUp(() {
    analytics = _MockAnalytics();
    crashlytics = _MockCrashlytics();
    when(
      () => analytics.logEvent(
        name: any(named: 'name'),
        parameters: any(named: 'parameters'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => analytics.logLogin(loginMethod: any(named: 'loginMethod')),
    ).thenAnswer((_) async {});
    when(
      () => crashlytics.recordError(any(), any(), reason: any(named: 'reason')),
    ).thenAnswer((_) async {});
    Telemetry.analytics = analytics;
    Telemetry.crashlytics = crashlytics;
  });

  tearDown(() {
    Telemetry.analytics = null;
    Telemetry.crashlytics = null;
  });

  group('screenName', () {
    String? name(String? n) => Telemetry.screenName(RouteSettings(name: n));

    test('strips query params', () {
      expect(name('/sign-in?mobile=01712345678'), '/sign-in');
    });

    test('never leaks the PIN', () {
      final result = name('/reg-success?mobile=017&userPin=1234');
      expect(result, isNot(contains('userPin')));
      expect(result, isNot(contains('1234')));
    });

    test('leaves names without query unchanged', () {
      expect(name('/home'), '/home');
    });

    test('null stays null', () {
      expect(name(null), isNull);
    });
  });

  test('paymentResult success logs value and currency', () {
    Telemetry.paymentResult('cash_in', success: true, amount: 50.5);
    verify(
      () => analytics.logEvent(
        name: 'payment_success',
        parameters: {'trns_type': 'cash_in', 'value': 50.5, 'currency': 'BDT'},
      ),
    ).called(1);
  });

  test('paymentResult failure without amount omits value', () {
    Telemetry.paymentResult('cash_in', success: false);
    verify(
      () => analytics.logEvent(
        name: 'payment_failure',
        parameters: {'trns_type': 'cash_in', 'currency': 'BDT'},
      ),
    ).called(1);
  });

  test('paymentStart logs trns_type', () {
    Telemetry.paymentStart('cash_out');
    verify(
      () => analytics.logEvent(
        name: 'payment_start',
        parameters: {'trns_type': 'cash_out'},
      ),
    ).called(1);
  });

  test('login logs pin method', () {
    Telemetry.login();
    verify(() => analytics.logLogin(loginMethod: 'pin')).called(1);
  });

  test('logout logs event', () {
    Telemetry.logout();
    verify(() => analytics.logEvent(name: 'logout')).called(1);
  });

  test('receipt logs receipt_<action>', () {
    Telemetry.receipt('print');
    verify(() => analytics.logEvent(name: 'receipt_print')).called(1);
  });

  test('nonFatal records error with reason', () {
    final stack = StackTrace.current;
    Telemetry.nonFatal(StateError, stack, 'why');
    verify(
      () => crashlytics.recordError(StateError, stack, reason: 'why'),
    ).called(1);
  });

  test('every call is a silent no-op when not initialised', () {
    Telemetry.analytics = null;
    Telemetry.crashlytics = null;
    expect(() {
      Telemetry.paymentStart('x');
      Telemetry.paymentResult('x', success: true, amount: 1);
      Telemetry.login();
      Telemetry.logout();
      Telemetry.receipt('share');
      Telemetry.nonFatal('e', StackTrace.current, 'r');
    }, returnsNormally);
  });

  test(
    'a rejected Firebase future never escapes as an uncaught error',
    () async {
      when(
        () => analytics.logEvent(
          name: any(named: 'name'),
          parameters: any(named: 'parameters'),
        ),
      ).thenAnswer((_) => Future<void>.error('boom'));
      when(
        () =>
            crashlytics.recordError(any(), any(), reason: any(named: 'reason')),
      ).thenAnswer((_) => Future<void>.error('boom'));
      final uncaught = <Object>[];
      await runZonedGuarded(() async {
        Telemetry.paymentStart('x');
        Telemetry.nonFatal('e', StackTrace.current, 'r');
        await Future<void>.delayed(Duration.zero);
      }, (e, _) => uncaught.add(e));
      expect(uncaught, isEmpty);
    },
  );

  test('trnsTypeName maps an index string to the enum name, else Unknown', () {
    expect(trnsTypeName(TrnsType.CashIn.index.toString()), 'CashIn');
    expect(trnsTypeName(null), 'Unknown');
    expect(trnsTypeName('abc'), 'Unknown');
    expect(trnsTypeName('-1'), 'Unknown');
    expect(trnsTypeName('${TrnsType.values.length}'), 'Unknown');
  });

  test('scrub hides FormatException text, passes other errors through', () {
    expect(Telemetry.scrub(FormatException('secret body')), FormatException);
    final other = StateError('x');
    expect(Telemetry.scrub(other), same(other));
  });
}
