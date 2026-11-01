import 'package:equatable/equatable.dart';

/// One label / value line of a receipt. Both strings arrive display-ready from
/// the API and are shown verbatim: no translation lookup, no reformatting.
final class ReceiptRow extends Equatable {
  const ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  /// What the paper prints for the value: the value itself, or `-` when the
  /// server sent nothing.
  String get displayValue => value.trim().isEmpty ? '-' : value;

  @override
  List<Object?> get props => [label, value];
}

/// A titled block of rows, e.g. "Billing Information".
final class ReceiptSection extends Equatable {
  const ReceiptSection({required this.title, required this.rows});

  final String title;
  final List<ReceiptRow> rows;

  bool get isEmpty => rows.isEmpty;

  @override
  List<Object?> get props => [title, rows];
}

/// Everything the receipt paper draws that came from the server. Branding —
/// title, footer line, PAID stamp, USSD code, TAP logo — is app configuration
/// and lives in `ReceiptBrandingConfig`, never here.
final class ReceiptData extends Equatable {
  const ReceiptData({required this.sections, this.logoUrl});

  /// The service's own logo (a biller icon). `null` or blank hides it; the
  /// TAP logo is drawn regardless.
  final String? logoUrl;

  /// Sections with at least one row. Empty sections are dropped on the way
  /// in, so the paper never draws an empty box.
  final List<ReceiptSection> sections;

  bool get hasLogo => logoUrl != null && logoUrl!.trim().isNotEmpty;

  bool get isEmpty => sections.isEmpty;

  @override
  List<Object?> get props => [logoUrl, sections];
}
