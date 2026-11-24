import 'package:agentapp/services/telemetry.dart';
import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:agentapp/receipt_kit/printer/printer.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/receipt_printing/receipt_printing.dart';
import 'agent_receipt_defaults.dart';
import 'package:agentapp/src/core/receipt/domain/receipt_repository.dart';
import 'agent_receipt_ports.dart';

bool _loading = false;
bool _printing = false;

/// Fetches the receipt for [transactionId] behind Agent's processing dialog
/// and opens it in the receipt_kit dialog. API errors show the same dialog
/// the old receipt screen showed. A call while one is loading is ignored.
Future<void> showAgentReceipt({
  required String transactionId,
  required String transactionType,
}) async {
  if (transactionId.isEmpty ||
      !ReceiptService.isServiceValueImplemented(transactionType) ||
      _loading) {
    return;
  }
  _loading = true;
  final ApiResult<ReceiptData> result;
  showProcessingDialog();
  try {
    result = await Get.find<ReceiptRepository>().load(
      ReceiptRequest(
        transactionId: transactionId,
        transactionType: transactionType,
      ),
    );
  } finally {
    Get.back(); // the processing dialog
    _loading = false;
  }

  final ReceiptData receipt;
  switch (result) {
    case ApiFailure(:final message):
      return _showError(message);
    case ApiSuccess(:final data):
      receipt = data;
  }
  final context = Get.context;
  if (context == null || !context.mounted) return;
  await showAppReceiptDialog(
    context: context,
    source: ReceiptSource.ready(receipt),
    config: ReceiptDialogConfig(
      branding: agentReceiptBranding(),
      actions: agentReceiptActions(),
      strings: agentReceiptStrings(),
      ports: agentReceiptPorts(),
      fileNameBase: 'TAP_Receipt_$transactionId',
      shareText: 'TAP_Receipt_$transactionId',
      onPrint: () => agentPrintReceipt(context, receipt),
    ),
  );
}

/// the old receipt screen error dialog, closing only itself:
/// no receipt route is pushed any more.
void _showError(String message) => showMessageDialog(
  isError: true,
  isDismissible: false,
  onClose: () => Get.back(),
  bodyContent: Text(message, textAlign: TextAlign.center),
  footerContent: Text(
    'back'.tr,
    style: TextStyle(fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
  ),
  footerBgColor: ErrorColor,
  footerWidgetOnTap: () => Get.back(),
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
