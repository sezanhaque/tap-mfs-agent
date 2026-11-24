import 'package:agentapp/services/telemetry.dart';
import 'package:agentapp/data/repository/receipt_details_repo.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:dio/dio.dart' show DioException;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:agentapp/receipt_kit/printer/printer.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/receipt_printing/receipt_printing.dart';
import 'agent_receipt_defaults.dart';
import 'package:agentapp/src/core/receipt/data/receipt_mapper.dart';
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
  ReceiptData? data;
  String? error;
  showProcessingDialog();
  try {
    final model = await Get.find<ReceiptDetailsRepo>().getReceiptData(
      transactionId: transactionId,
      transactionType: transactionType,
    );
    if (isReceiptErrorResponse(model)) {
      error = model.responseMessage ?? 'data_not_found'.tr;
    } else {
      data = toReceiptData(model);
      if (data.sections.isEmpty) error = 'data_not_found'.tr;
    }
  } on DioException catch (e) {
    // Non-2xx arrives as an exception; surface the server message.
    final dynamic body = e.response?.data;
    error = getResponseMessage(
      Response<dynamic>(
        statusCode: e.response?.statusCode,
        body: body is Map ? body : null,
        statusText: e.response?.statusMessage,
      ),
    );
  } catch (_) {
    error = 'something_went_wrong'.tr;
  } finally {
    Get.back(); // the processing dialog
    _loading = false;
  }

  if (error != null) return _showError(error);
  final receipt = data!;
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
