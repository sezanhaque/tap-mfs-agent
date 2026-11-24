import 'package:agentapp/helper/app_utlis.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  Future<void> alreadyRunning() async => throw PlatformException(
    code: 'PermissionHandler.PermissionManager',
    message: 'A request for permissions is already running',
  );

  testWidgets('a failed request closes the screen and shows the error', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    int declined = 0;

    await getCameraDisclosure(
      onAccept: alreadyRunning,
      onDecline: () => declined++,
    );
    await tester.pump();

    expect(declined, 1);
    expect(find.text('error_requesting_permission'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('a failed request without onDecline only shows the error', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));

    await getCameraDisclosure(onAccept: alreadyRunning);
    await tester.pump();

    expect(find.text('error_requesting_permission'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('a completed request does not decline', (tester) async {
    int accepted = 0, declined = 0;

    await getCameraDisclosure(
      onAccept: () async => accepted++,
      onDecline: () => declined++,
    );

    expect((accepted, declined), (1, 0));
  });
}
