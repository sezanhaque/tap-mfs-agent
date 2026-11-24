import 'package:agentapp/receipt_kit/ui/kit_button.dart';
import 'package:agentapp/receipt_kit/ui/kit_tokens.dart';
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

  testWidgets('loading shows only the spinner: no prefix or suffix icon', (
    tester,
  ) async {
    await _pump(
      tester,
      KitButton.text(
        text: 'Save',
        isLoading: true,
        prefixIcon: const Icon(Icons.download_rounded),
        suffixIcon: const Icon(Icons.close_rounded),
        onPressed: () {},
      ),
    );

    expect(find.byType(Icon), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('a block button fills its cell with square corners', (
    tester,
  ) async {
    await _pump(
      tester,
      SizedBox(
        width: 120,
        height: 52,
        child: KitButton.text(
          text: 'Save',
          size: KitButtonSize.block,
          onPressed: () {},
        ),
      ),
    );

    final material = find.descendant(
      of: find.byType(TextButton),
      matching: find.byType(Material),
    );
    expect(tester.getSize(material), const Size(120, 52));
    final shape = tester.widget<Material>(material).shape;
    expect(shape, isA<RoundedRectangleBorder>());
    expect((shape! as RoundedRectangleBorder).borderRadius, BorderRadius.zero);
  });

  group('outline', () {
    Material material(WidgetTester tester) => tester.widget<Material>(
      find.descendant(
        of: find.byType(OutlinedButton),
        matching: find.byType(Material),
      ),
    );

    testWidgets('has a primary border, primary text and 8 px corners', (
      tester,
    ) async {
      await _pump(tester, KitButton.outline(text: 'Share', onPressed: () {}));

      final shape = material(tester).shape! as RoundedRectangleBorder;
      expect(shape.side.color, KitColors.primary);
      expect(shape.borderRadius, BorderRadius.circular(8));
      expect(material(tester).textStyle?.color, KitColors.primary);
    });

    testWidgets('turns grey when disabled', (tester) async {
      await _pump(
        tester,
        KitButton.outline(text: 'Share', isDisabled: true, onPressed: () {}),
      );

      final shape = material(tester).shape! as RoundedRectangleBorder;
      expect(shape.side.color, KitColors.outlineVariant);
      expect(material(tester).textStyle?.color, KitColors.suvaGray);
    });
  });
}
