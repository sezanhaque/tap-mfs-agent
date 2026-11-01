import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agentapp/receipt_kit/receipt/app_receipt_actions_config.dart';

void main() {
  test('defaults to every action on, on phones', () {
    final resolved = const ReceiptActionsConfig().resolved(
      TargetPlatform.android,
    );
    expect(resolved.save, isTrue);
    expect(resolved.share, isTrue);
    expect(resolved.print, isTrue);
    expect(resolved.hasAny, isTrue);
    expect(resolved.count, 3);
  });

  test('print is dropped off phones and when unsupported', () {
    expect(
      const ReceiptActionsConfig().resolved(TargetPlatform.macOS).print,
      isFalse,
    );
    expect(
      const ReceiptActionsConfig()
          .resolved(TargetPlatform.iOS, printSupported: false)
          .print,
      isFalse,
    );
    expect(
      const ReceiptActionsConfig().resolved(TargetPlatform.iOS).print,
      isTrue,
    );
  });

  test('switches are honoured individually', () {
    final resolved = const ReceiptActionsConfig(
      save: false,
      share: true,
      print: false,
    ).resolved(TargetPlatform.android);
    expect(resolved.save, isFalse);
    expect(resolved.share, isTrue);
    expect(resolved.print, isFalse);
    expect(resolved.count, 1);
  });

  test('all off hides the bar', () {
    final resolved = const ReceiptActionsConfig(
      save: false,
      share: false,
      print: false,
    ).resolved(TargetPlatform.android);
    expect(resolved.hasAny, isFalse);
  });

  // Agent decision: Print is Android-only, the caller passes printSupported.
  test(
    'printSupported false hides Print, Save and Share follow their flags',
    () {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        final resolved = const ReceiptActionsConfig(
          share: false,
        ).resolved(platform, printSupported: false);
        expect(resolved.print, isFalse, reason: '$platform');
        expect(resolved.save, isTrue, reason: '$platform');
        expect(resolved.share, isFalse, reason: '$platform');
        expect(resolved.count, 1, reason: '$platform');
      }
    },
  );

  test('each of Save, Share and Print hides when its own flag is off', () {
    final noSave = const ReceiptActionsConfig(
      save: false,
    ).resolved(TargetPlatform.android);
    expect((noSave.save, noSave.share, noSave.print), (false, true, true));

    final noShare = const ReceiptActionsConfig(
      share: false,
    ).resolved(TargetPlatform.android);
    expect((noShare.save, noShare.share, noShare.print), (true, false, true));

    final noPrint = const ReceiptActionsConfig(
      print: false,
    ).resolved(TargetPlatform.android);
    expect((noPrint.save, noPrint.share, noPrint.print), (true, true, false));
  });
}
