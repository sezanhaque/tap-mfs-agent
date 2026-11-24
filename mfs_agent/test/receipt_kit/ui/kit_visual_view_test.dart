import 'package:agentapp/receipt_kit/ui/kit_visual.dart';
import 'package:agentapp/receipt_kit/ui/kit_visual_view.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a warmed bundled raster is drawn on the first frame', (
    tester,
  ) async {
    const logo = KitVisual.asset(path: ImageConstants.TAP_LOGO, size: 56);
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(SizedBox).first);

    await tester.runAsync(() => precacheKitVisual(logo, context: context));
    await tester.pumpWidget(
      const MaterialApp(home: KitVisualView(visual: logo)),
    );

    // Until it is decoded the view is an empty slot.
    expect(find.byType(RawImage), findsOneWidget);
  });
}
