import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agentapp/receipt_kit/receipt/app_receipt_actions_config.dart';
import 'package:agentapp/receipt_kit/receipt/app_receipt_strings.dart';
import 'package:agentapp/receipt_kit/receipt/widgets/app_receipt_action_bar.dart';

/// Plain `MaterialApp` pump (Merchant's helper also wraps `ScreenUtilInit`).
Future<void> pumpApp(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  await tester.pump();
}

const _strings = ReceiptStrings(
  close: 'Close',
  save: 'Save',
  share: 'Share',
  print: 'Print',
  savedToGallery: '',
  saveFailed: '',
  shareFailed: '',
  permissionDenied: '',
  notEnoughStorage: '',
  openSettings: '',
  genericError: '',
  retry: '',
);

Future<void> _pump(
  WidgetTester tester,
  ResolvedReceiptActionsConfig actions, {
  void Function()? onSave,
}) => pumpApp(
  tester,
  AppReceiptActionBar(
    actions: actions,
    strings: _strings,
    busy: null,
    onSave: onSave ?? () {},
    onShare: (_) {},
    onPrint: () {},
  ),
);

void main() {
  testWidgets('all three with two dividers', (tester) async {
    await _pump(
      tester,
      const ResolvedReceiptActionsConfig(save: true, share: true, print: true),
    );
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Print'), findsOneWidget);
    expect(find.byType(VerticalDivider), findsNWidgets(2));
  });

  testWidgets('a hidden action leaves no gap or divider', (tester) async {
    await _pump(
      tester,
      const ResolvedReceiptActionsConfig(save: true, share: false, print: true),
    );
    expect(find.text('Share'), findsNothing);
    expect(find.byType(VerticalDivider), findsOneWidget);
    // The two remaining buttons split the width between them.
    final save = tester.getSize(
      find
          .ancestor(of: find.text('Save'), matching: find.byType(Expanded))
          .first,
    );
    final print = tester.getSize(
      find
          .ancestor(of: find.text('Print'), matching: find.byType(Expanded))
          .first,
    );
    expect(save.width, print.width);
  });

  testWidgets('one action fills the bar', (tester) async {
    await _pump(
      tester,
      const ResolvedReceiptActionsConfig(
        save: false,
        share: true,
        print: false,
      ),
    );
    expect(find.byType(VerticalDivider), findsNothing);
    expect(find.text('Share'), findsOneWidget);
  });

  testWidgets('all off renders nothing', (tester) async {
    await _pump(
      tester,
      const ResolvedReceiptActionsConfig(
        save: false,
        share: false,
        print: false,
      ),
    );
    expect(find.byType(SizedBox), findsOneWidget);
    expect(tester.getSize(find.byType(AppReceiptActionBar)), Size.zero);
  });

  testWidgets('a tap reaches the callback', (tester) async {
    var saved = 0;
    await _pump(
      tester,
      const ResolvedReceiptActionsConfig(save: true, share: true, print: true),
      onSave: () => saved++,
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(saved, 1);
  });

  testWidgets('each pressed area fills its whole cell, up to the dividers', (
    tester,
  ) async {
    await _pump(
      tester,
      const ResolvedReceiptActionsConfig(save: true, share: true, print: true),
    );
    final buttons = find.descendant(
      of: find.byType(TextButton),
      matching: find.byType(Material),
    );
    expect(buttons, findsNWidgets(3));
    for (final element in buttons.evaluate()) {
      final box = element.renderObject! as RenderBox;
      expect(box.size.height, AppReceiptActionBar.height);
    }
  });
}
