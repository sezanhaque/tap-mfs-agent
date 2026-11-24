import 'package:agentapp/services/telemetry.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_bloc.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_event.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:agentapp/receipt_kit/printer/printer.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/receipt_printing/receipt_printing.dart';

import 'agent_receipt_defaults.dart';
import 'agent_receipt_ports.dart';

bool _printing = false;

/// Asks [ReceiptDownloadBloc] for the receipt of [transactionId]; the
/// `AgentReceiptListener` shows the result. Callers decide whether a type has
/// a receipt: this does not filter.
void showAgentReceipt({
  required String transactionId,
  required String transactionType,
}) => Get.find<ReceiptDownloadBloc>().add(
  ReceiptRequested(
    ReceiptRequest(
      transactionId: transactionId,
      transactionType: transactionType,
    ),
  ),
);

/// Starts [data] on the app's [PrintJobService] and opens the printer sheet
/// over [context]; closing the sheet cancels the job. A second call while
/// the sheet is open is ignored, so a double tap starts one job.
Future<void> agentPrintReceipt(BuildContext context, ReceiptData data) async {
  if (_printing) return;
  _printing = true;
  Telemetry.receipt('print');
  try {
    final service = Get.find<PrintJobService>();
    printReceipt(
      data,
      branding: agentReceiptBranding(),
      service: service,
      label: 'receipt',
    );
    await showAppPrinterSheet(
      context: context,
      service: service,
      strings: agentPrinterStrings(),
      showMessage: (message) =>
          agentShowReceiptMessage(message, kind: ReceiptMessageKind.success),
    );
  } finally {
    _printing = false;
  }
}
