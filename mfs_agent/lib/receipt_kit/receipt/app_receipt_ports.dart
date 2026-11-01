import 'dart:typed_data';
import 'dart:ui' show Rect;

/// How a save or share ended, as the dialog needs to report it.
enum ReceiptExportOutcome {
  success,

  /// Photo access refused — once, or for good. The dialog offers Settings in
  /// both cases; the platform does not reliably tell them apart.
  permissionDenied,
  notEnoughStorage,
  failed,
}

/// Saves a PNG to the gallery as `[fileName].png`.
typedef ReceiptSaveImage =
    Future<ReceiptExportOutcome> Function(
      Uint8List png, {
      required String fileName,
    });

/// Opens the share sheet with a PNG named `[fileName].png` and [text].
/// [origin] is the iPad popover anchor.
typedef ReceiptShareImage =
    Future<ReceiptExportOutcome> Function(
      Uint8List png, {
      required String fileName,
      String? text,
      Rect? origin,
    });

/// The kind of message [ReceiptPorts.showMessage] shows.
enum ReceiptMessageKind { success, failure, warning }

/// What the receipt dialog needs from the app but may not import: the gallery
/// and share plugins, the snack bar, app settings and haptics. The app wires
/// its own in `appReceiptPorts()` (`shared/helpers`); tests pass fakes.
final class ReceiptPorts {
  const ReceiptPorts({
    required this.saveImage,
    required this.shareImage,
    required this.showMessage,
    required this.openSettings,
    required this.haptic,
  });

  final ReceiptSaveImage saveImage;
  final ReceiptShareImage shareImage;

  /// [onAction] non-null adds a button labelled [actionLabel] to the message.
  final void Function(
    String message, {
    required ReceiptMessageKind kind,
    String? actionLabel,
    void Function()? onAction,
  })
  showMessage;

  /// The app's system settings page, for a refused photo permission.
  final Future<void> Function() openSettings;
  final Future<void> Function() haptic;
}
