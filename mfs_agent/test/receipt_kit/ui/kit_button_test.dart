import 'package:agentapp/receipt_kit/ui/kit_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The host app's theme paints every TextButton white (lib/main.dart).
final _hostTheme = ThemeData(
  textButtonTheme: const TextButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(Colors.white),
    ),
  ),
);

Future<void> _pump(WidgetTester tester, Widget button) => tester.pumpWidget(
  MaterialApp(
    theme: _hostTheme,
    home: Scaffold(body: Center(child: button)),
  ),
);

Color? _background(WidgetTester tester) {
  final material = tester.widget<Material>(
    find.descendant(of: find.byType(TextButton), matching: find.byType(Material)),
  );
  return material.color;
}

void main() {
  testWidgets('a text button stays transparent under a host theme that fills TextButtons', (
    tester,
  ) async {
    await _pump(tester, KitButton.text(text: 'Close', onPressed: () {}));

    expect(_background(tester), Colors.transparent);
  });

  testWidgets('a compact button draws smaller than 48 dp but keeps a 48 dp tap target', (
    tester,
  ) async {
    await _pump(
      tester,
      KitButton.text(
        text: 'Close',
        size: KitButtonSize.compact,
        customColor: Colors.black,
        suffixIcon: const Icon(Icons.close_rounded, size: 18),
        onPressed: () {},
      ),
    );

    final drawn = tester.getSize(
      find.descendant(of: find.byType(TextButton), matching: find.byType(Material)),
    );
    expect(drawn.height, lessThan(48));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
