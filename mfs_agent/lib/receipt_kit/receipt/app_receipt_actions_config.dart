import 'package:flutter/foundation.dart';

/// Which of Save / Share / Print the receipt dialog offers (B12). Built per
/// app, not a remote flag (B22). The dialog never reads this directly: it
/// reads [resolved], which applies the platform rules.
final class ReceiptActionsConfig {
  const ReceiptActionsConfig({
    this.save = true,
    this.share = true,
    this.print = true,
  });

  final bool save;
  final bool share;
  final bool print;

  /// Printing needs a Bluetooth stack, so it is a phone-only action; a
  /// caller that knows the printer module is unavailable passes
  /// [printSupported] false.
  ResolvedReceiptActionsConfig resolved(
    TargetPlatform platform, {
    bool printSupported = true,
  }) => ResolvedReceiptActionsConfig(
    save: save,
    share: share,
    print:
        print &&
        printSupported &&
        (platform == TargetPlatform.android || platform == TargetPlatform.iOS),
  );
}

/// [ReceiptActionsConfig] after the platform rules.
final class ResolvedReceiptActionsConfig {
  const ResolvedReceiptActionsConfig({
    required this.save,
    required this.share,
    required this.print,
  });

  final bool save;
  final bool share;
  final bool print;

  /// False hides the whole action bar.
  bool get hasAny => save || share || print;

  int get count => (save ? 1 : 0) + (share ? 1 : 0) + (print ? 1 : 0);
}
