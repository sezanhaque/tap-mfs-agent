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

/// Must be in the app's `navigatorObservers`.
final agentPageObserver = AgentPageObserver();

/// The page under any dialogs and sheets. GetX cannot tell: after a popup
/// closes onto another one, [Get.currentRoute] can name a popup, and a
/// redirect can land on a page of the same name.
class AgentPageObserver extends NavigatorObserver {
  final _pages = <Route<dynamic>>[];

  Route<dynamic>? get current => _pages.where((r) => r.isActive).lastOrNull;

  void _add(Route<dynamic>? route) {
    _pages.removeWhere((r) => !r.isActive);
    if (route is PageRoute) _pages.add(route);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _add(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _add(newRoute);
}

/// Shows [ReceiptDownloadBloc]'s state: Agent's processing dialog while it
/// loads, then the receipt dialog or the error dialog. A result for a page
/// that is gone (a session redirect) is dropped. It sits above the Navigator,
/// so dialogs go through [Get.context].
class AgentReceiptListener extends StatefulWidget {
  const AgentReceiptListener({super.key, required this.child});

  final Widget child;

  @override
  State<AgentReceiptListener> createState() => _AgentReceiptListenerState();
}

class _AgentReceiptListenerState extends State<AgentReceiptListener> {
  Route<dynamic>? _processing;
  Route<dynamic>? _page;

  void _onState(BuildContext _, ReceiptDownloadState state) {
    if (state is ReceiptLoading) {
      _page = agentPageObserver.current;
      assert(_page != null, 'add agentPageObserver to navigatorObservers');
      showProcessingDialog();
      // The route just pushed: GetX records it synchronously.
      _processing = Get.rawRoute;
      return;
    }
    _closeProcessing();
    if (agentPageObserver.current != _page) return;
    switch (state) {
      case ReceiptIdle():
      case ReceiptLoading():
        break;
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

  /// Closes our dialog and nothing else: a redirect or a push may have closed
  /// it already, or opened something over it.
  void _closeProcessing() {
    final route = _processing;
    _processing = null;
    if (route == null || !route.isActive) return;
    if (route.isCurrent) {
      route.navigator!.pop();
    } else {
      route.navigator!.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<ReceiptDownloadBloc, ReceiptDownloadState>(
        bloc: Get.find<ReceiptDownloadBloc>(),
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
