import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_bloc.dart';
import 'package:agentapp/src/core/receipt/bloc/receipt_download_state.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import 'agent_receipt_defaults.dart';
import 'agent_receipt_launcher.dart';
import 'agent_receipt_ports.dart';

/// Shows [ReceiptDownloadBloc]'s state: Agent's processing dialog while it
/// loads, then the receipt dialog or the error dialog. It sits above the
/// Navigator, so dialogs go through [Get.context].
class AgentReceiptListener extends StatefulWidget {
  const AgentReceiptListener({super.key, required this.child, this.bloc});

  final Widget child;
  final ReceiptDownloadBloc? bloc;

  @override
  State<AgentReceiptListener> createState() => _AgentReceiptListenerState();
}

class _AgentReceiptListenerState extends State<AgentReceiptListener> {
  bool _processingOpen = false;

  void _onState(BuildContext _, ReceiptDownloadState state) {
    if (state is! ReceiptLoading && _processingOpen) {
      _processingOpen = false;
      // A session redirect (Get.offAll) already removed the dialog: popping
      // then would close the new page.
      if (Get.isDialogOpen ?? false) Get.back();
    }
    switch (state) {
      case ReceiptIdle():
        break;
      case ReceiptLoading():
        _processingOpen = true;
        showProcessingDialog();
      case ReceiptLoaded():
        _showReceipt(state);
      case ReceiptFailed(:final message, :final handledElsewhere):
        if (handledElsewhere) break;
        _showError(
          message == null || message.trim().isEmpty
              ? 'something_went_wrong'.tr
              : message,
        );
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<ReceiptDownloadBloc, ReceiptDownloadState>(
        bloc: widget.bloc ?? Get.find<ReceiptDownloadBloc>(),
        listener: _onState,
        child: widget.child,
      );
}

Future<void> _showReceipt(ReceiptLoaded state) async {
  final context = Get.context;
  if (context == null || !context.mounted) return;
  final receipt = state.data;
  final id = state.request.transactionId;
  await showAppReceiptDialog(
    context: context,
    source: ReceiptSource.ready(receipt),
    config: ReceiptDialogConfig(
      branding: agentReceiptBranding(),
      actions: agentReceiptActions(),
      strings: agentReceiptStrings(),
      ports: agentReceiptPorts(),
      fileNameBase: 'TAP_Receipt_$id',
      shareText: 'TAP_Receipt_$id',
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
