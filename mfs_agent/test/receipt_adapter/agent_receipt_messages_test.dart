import 'dart:math' as math;

import 'package:agentapp/receipt_adapter/agent_receipt_defaults.dart';
import 'package:agentapp/receipt_adapter/agent_receipt_ports.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

const _data = ReceiptData(
  sections: [
    ReceiptSection(
      title: 'Payment',
      rows: [ReceiptRow(label: 'Id', value: 'X1')],
    ),
  ],
);

/// GetMaterialApp with the receipt dialog open over a Scaffold page.
Future<void> _openDialog(WidgetTester tester, ReceiptPorts ports) async {
  await tester.pumpWidget(
    const GetMaterialApp(home: Scaffold(body: SizedBox())),
  );
  showAppReceiptDialog(
    context: Get.context!,
    source: const ReceiptSource.ready(_data),
    config: ReceiptDialogConfig(
      branding: agentReceiptBranding(),
      actions: const ResolvedReceiptActionsConfig(
        save: true,
        share: true,
        print: false,
      ),
      strings: agentReceiptStrings(),
      ports: ports,
      fileNameBase: 'TAP_Receipt_X1',
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(AppReceiptDialog), findsOneWidget);
}

/// Lets the message's dismiss timer run out so no timer is left pending.
Future<void> _expire(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 7));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(Get.reset);

  testWidgets('a message shows above the receipt dialog, hit-testable', (
    tester,
  ) async {
    final ports = agentReceiptPorts();
    await _openDialog(tester, ports);

    ports.showMessage('Receipt saved', kind: ReceiptMessageKind.success);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Receipt saved').hitTestable(), findsOneWidget);
    await _expire(tester);
    expect(find.text('Receipt saved'), findsNothing);
  });

  testWidgets('the action button shows above the dialog and runs once', (
    tester,
  ) async {
    final ports = agentReceiptPorts();
    await _openDialog(tester, ports);
    var taps = 0;

    ports.showMessage(
      'Allow photo access',
      kind: ReceiptMessageKind.warning,
      actionLabel: 'Open Settings',
      onAction: () => taps++,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Open Settings').hitTestable());
    await tester.pumpAndSettle();
    expect(taps, 1);
    // The bar closes on its action; the dialog stays.
    expect(find.text('Allow photo access'), findsNothing);
    expect(find.byType(AppReceiptDialog), findsOneWidget);
  });

  testWidgets('refused photo access on Save offers Open Settings, which opens '
      'app settings once', (tester) async {
    var settings = 0;
    final ports = agentReceiptPorts(
      hasAccess: () async => false,
      requestAccess: () async => false,
      openSettings: () async => settings++,
    );
    await _openDialog(tester, ports);

    await tester.tap(find.text('save'));
    // The capture runs on real async work.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      if (find.text('receipt_permission_denied').evaluate().isNotEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('receipt_permission_denied').hitTestable(),
      findsOneWidget,
    );
    await tester.tap(find.text('open_app_settings').hitTestable());
    await tester.pumpAndSettle();
    expect(settings, 1);
  });

  // Success (white on PrimaryColor, ~2.8:1) is left as Agent's app-wide
  // snack bar colour by the controller's ruling; see the task report.
  for (final kind in [ReceiptMessageKind.warning, ReceiptMessageKind.failure]) {
    testWidgets('$kind bar: message and action meet WCAG AA contrast', (
      tester,
    ) async {
      final ports = agentReceiptPorts();
      await _openDialog(tester, ports);
      ports.showMessage('msg', kind: kind, actionLabel: 'act', onAction: () {});
      await tester.pump(const Duration(milliseconds: 400));

      final background = tester
          .widget<Material>(
            find
                .ancestor(of: find.text('msg'), matching: find.byType(Material))
                .first,
          )
          .color!;
      double ratio(Color a, Color b) {
        final la = a.computeLuminance(), lb = b.computeLuminance();
        return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
      }

      for (final label in ['msg', 'act']) {
        final color = tester.widget<Text>(find.text(label)).style!.color!;
        expect(
          ratio(color, background),
          greaterThanOrEqualTo(4.5),
          reason: '$label on $kind',
        );
      }
      await _expire(tester);
    });
  }

  testWidgets('a new message replaces the previous one', (tester) async {
    final ports = agentReceiptPorts();
    await _openDialog(tester, ports);

    ports.showMessage('first', kind: ReceiptMessageKind.failure);
    await tester.pump();
    ports.showMessage('second', kind: ReceiptMessageKind.failure);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('first'), findsNothing);
    expect(find.text('second').hitTestable(), findsOneWidget);
    await _expire(tester);
  });
}
