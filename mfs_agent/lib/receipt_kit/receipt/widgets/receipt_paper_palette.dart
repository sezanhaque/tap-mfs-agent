import 'dart:ui';

/// The paper's own colours, forced regardless of the app theme (§4.5): the
/// saved picture and the printed receipt must look the same on every device,
/// in dark mode and in light. These are therefore deliberately **not** theme
/// roles — the paper is a document, not a surface.
abstract final class ReceiptPaperPalette {
  static const Color paper = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF000000);
  static const Color value = Color(0xFF3C3C3C);
  static const Color muted = Color(0xFF909090);

  /// Dashed outlines and dividers.
  static const Color dash = Color(0xD9909090);
}
