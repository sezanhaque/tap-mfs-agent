/// Every string the receipt dialog shows, already translated. Built in the
/// app layer (`appReceiptStrings()` in `shared/helpers`), because
/// `lib/src/shared` never calls `.tr()`.
final class ReceiptStrings {
  const ReceiptStrings({
    required this.close,
    required this.save,
    required this.share,
    required this.print,
    required this.savedToGallery,
    required this.saveFailed,
    required this.shareFailed,
    required this.permissionDenied,
    required this.notEnoughStorage,
    required this.openSettings,
    required this.genericError,
    required this.retry,
  });

  /// Label and screen-reader text of the Close control.
  final String close;
  final String save;
  final String share;
  final String print;
  final String savedToGallery;
  final String saveFailed;
  final String shareFailed;

  /// Photo access refused. Shown with an [openSettings] action.
  final String permissionDenied;
  final String notEnoughStorage;
  final String openSettings;

  /// The receipt could not be loaded (loader variant of the dialog).
  final String genericError;
  final String retry;
}
