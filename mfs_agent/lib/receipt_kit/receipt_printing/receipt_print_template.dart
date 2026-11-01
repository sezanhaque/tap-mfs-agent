import '../core/printer/print_document.dart';
import '../core/receipt/receipt_data.dart';
import '../receipt/app_receipt_branding_config.dart';

/// `ReceiptData` → `PrintDocument`. The one seam between the receipt and the
/// printer modules: a different paper design is a different template, and
/// nothing below it (rasteriser, encoder, transport) changes.
abstract interface class ReceiptPrintTemplate {
  PrintDocument build(ReceiptData data, ReceiptBrandingConfig branding);
}
