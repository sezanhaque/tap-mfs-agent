import '../core/receipt/receipt_data.dart';
import '../printer/print_job.dart';
import '../printer/print_job_service.dart';
import '../receipt/app_receipt_branding_config.dart';
import 'default_receipt_print_template.dart';
import 'receipt_print_template.dart';

/// Builds the print job for [data] and hands it to the printer module. The
/// caller then opens the printer sheet, which shows the job's progress.
void printReceipt(
  ReceiptData data, {
  required ReceiptBrandingConfig branding,
  required PrintJobService service,
  ReceiptPrintTemplate template = const DefaultReceiptPrintTemplate(),
  String? label,
}) {
  service.start(
    PrintJob(document: template.build(data, branding), label: label),
  );
}
