import 'dart:developer';
import 'dart:typed_data';

import 'package:agentapp/controller/printer_controller.dart';
import 'package:agentapp/controller/receipt_details_controller.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/api/services/receipt_details_api_service.dart';
import 'package:agentapp/data/repository/receipt_details_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/services/image_service.dart';
import 'package:agentapp/services/receipt_renderer.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/screens/home/printer_selector_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The long-running action currently occupying the receipt action bar. Only one
/// can run at a time, because all three share the same rendered PNG.
enum _ReceiptAction { download, share, print }

// ignore: must_be_immutable
class ReceiptDetailsScreen extends StatelessWidget {
  late final String? transactionId;
  late final String? transactionType;
  late final String? fileName;
  late final dynamic argumentData = Get.arguments;

  final ScrollController _scrollController = ScrollController();

  /// Memoized render so the PNG is generated once and reused by the preview,
  /// download and share paths.
  Future<Uint8List>? _renderFuture;

  /// Memoized receipt content for the print path.
  Future<ReceiptData>? _receiptDataFuture;

  /// Which action is running, or null when the action bar is idle. The running
  /// action shows a spinner and the other two are disabled.
  final Rx<_ReceiptAction?> _busyAction = Rx<_ReceiptAction?>(null);

  ReceiptDetailsScreen({super.key});

  /// Render the receipt PNG once and cache the future.
  Future<Uint8List> _renderReceipt(ReceiptDetailsController controller) {
    return _renderFuture ??= () async {
      final ReceiptData data = await ReceiptRenderer.fromResponse(
        controller.receiptDetailsResponseDataModel!,
      );
      return ReceiptRenderer().render(data);
    }();
  }

  /// The receipt's structured content, used by the printer.
  ///
  /// Printing takes this rather than the rendered PNG: receipts go to the
  /// printer as ESC/POS text, so the printer needs the rows themselves, not a
  /// picture of them.
  Future<ReceiptData> _receiptData(ReceiptDetailsController controller) {
    return _receiptDataFuture ??= ReceiptRenderer.fromResponse(
      controller.receiptDetailsResponseDataModel!,
    );
  }

  /// Run [body] as [action], keeping the other actions disabled meanwhile.
  Future<void> _runAction(
    _ReceiptAction action,
    Future<void> Function() body,
  ) async {
    if (_busyAction.value != null) return;
    _busyAction.value = action;

    try {
      await body();
    } catch (e) {
      log("Error in receipt action ${action.name}: $e");
      // Surface it: an action that silently does nothing reads as a dead
      // button, which is harder to diagnose than an explicit failure.
      showSnackBar(
        message: 'something_went_wrong'.tr,
        type: SnackbarType.Failed.index,
      );
    } finally {
      _busyAction.value = null;
    }
  }

  /// On download button pressed, reuse the rendered PNG and download it.
  Future<void> _onDownloadButtonPressed({
    required ReceiptDetailsController controller,
  }) {
    return _runAction(_ReceiptAction.download, () async {
      final Uint8List bytes = await _renderReceipt(controller);
      await ImageService.saveOrSharePngBytes(
        bytes: bytes,
        fileName: fileName!,
        option: RECEIPT_DOWNLOAD_OPTION.DOWNLOAD.index,
      );
    });
  }

  /// On share button pressed, reuse the rendered PNG and share it.
  Future<void> _onShareButtonPressed({
    required ReceiptDetailsController controller,
  }) {
    return _runAction(_ReceiptAction.share, () async {
      final Uint8List bytes = await _renderReceipt(controller);
      await ImageService.saveOrSharePngBytes(
        bytes: bytes,
        fileName: fileName!,
        option: RECEIPT_DOWNLOAD_OPTION.SHARE.index,
      );
    });
  }

  /// On print button pressed, send the rendered PNG to the Bluetooth printer.
  ///
  /// The picker opens on every print rather than reusing the last printer:
  /// agents share handsets and often have several printers in range, so a
  /// remembered choice would quietly send receipts to the wrong machine. The
  /// previous choice is still highlighted in the picker as the likely pick.
  Future<void> _onPrintButtonPressed({
    required ReceiptDetailsController controller,
  }) {
    return _runAction(_ReceiptAction.print, () async {
      final BluetoothInfo? selected = await showPrinterSelectorBottomSheet();
      // Agent dismissed the picker without choosing — nothing to print to.
      if (selected == null) return;

      final ReceiptData data = await _receiptData(controller);
      await PrinterController.instance.printReceipt(
        data,
        macAddress: selected.macAdress,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    Get.lazyPut<ReceiptDetailsRepo>(
      () => ReceiptDetailsRepo(
        apiClient: Get.find<ApiClient>(),
        receiptDetailsApiService: Get.find<ReceiptDetailsApiService>(),
        sharedPreferences: Get.find<SharedPreferences>(),
      ),
    );

    Get.lazyPut<ReceiptDetailsController>(
      () => ReceiptDetailsController(
        receiptDetailsRepo: Get.find<ReceiptDetailsRepo>(),
        sharedPreferences: Get.find<SharedPreferences>(),
      ),
    );

    return SafeArea(
      child: GetBuilder<ReceiptDetailsController>(
        initState: (_) async {
          ReceiptDetailsController controller =
              ReceiptDetailsController.instance;

          transactionId = argumentData[0]["transactionId"];
          transactionType = argumentData[1]["transactionType"];
          fileName = 'TAP_Receipt_$transactionId';

          controller.getReceiptData(
            transactionId: transactionId!,
            transactionType: transactionType!,
          );
        },
        builder: (controller) {
          return Scaffold(
            body: Obx(() {
              if (controller.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              } else if (controller.receiptDetailsResponseDataModel == null) {
                return Center(child: Text("data_not_found".tr));
              } else {
                return Stack(
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        margin: const EdgeInsets.only(
                          top: 50,
                          bottom: 20,
                          left: 20,
                          right: 20,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadiusMedium,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 50.0,
                              spreadRadius: 100.0,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                controller: _scrollController,
                                child: _receiptPreview(controller),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: _buildIconButton(
                                        context,
                                        icon: Icons.download,
                                        label: 'download'.tr,
                                        loadingLabel: 'downloading'.tr,
                                        action: _ReceiptAction.download,
                                        onPressed: () async =>
                                            await _onDownloadButtonPressed(
                                              controller: controller,
                                            ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 40,
                                    child: VerticalDivider(
                                      color: HeaderFrontColor,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 4,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: _buildIconButton(
                                        context,
                                        icon: Icons.share,
                                        label: 'share'.tr,
                                        loadingLabel: 'sharing'.tr,
                                        action: _ReceiptAction.share,
                                        onPressed: () async =>
                                            await _onShareButtonPressed(
                                              controller: controller,
                                            ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 40,
                                    child: VerticalDivider(
                                      color: HeaderFrontColor,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 4,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: _buildIconButton(
                                        context,
                                        icon: Icons.print,
                                        label: 'print'.tr,
                                        loadingLabel: 'printing'.tr,
                                        action: _ReceiptAction.print,
                                        onPressed: () async =>
                                            await _onPrintButtonPressed(
                                              controller: controller,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: SizeConfig.screenHeight! * 0.02,
                      right: SizeConfig.screenWidth! * 0.04,
                      child: GestureDetector(
                        onTap: () => Get.back(),
                        child: Row(
                          children: [
                            Text(
                              "close".tr,
                              style: TextStyle(color: PrimaryColor),
                            ),
                            Icon(Icons.close, size: 25.0, color: PrimaryColor),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }
            }),
          );
        },
      ),
    );
  }

  /// Preview of the actual rendered receipt PNG (WYSIWYG with download/share).
  Widget _receiptPreview(ReceiptDetailsController controller) {
    return FutureBuilder<Uint8List>(
      future: _renderReceipt(controller),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.85,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || snapshot.hasError) {
          return SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.85,
            child: Center(child: Text("something_went_wrong".tr)),
          );
        }
        return Image.memory(
          snapshot.data!,
          fit: BoxFit.fitWidth,
          width: double.infinity,
          filterQuality: FilterQuality.high,
        );
      },
    );
  }

  /// Build a custom button only for this screen.
  ///
  /// [action] identifies the button so it can show a spinner while it is the
  /// running action, and disable itself while any other action is running.
  Widget _buildIconButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String loadingLabel,
    required VoidCallback onPressed,
    required _ReceiptAction action,
  }) {
    return Obx(() {
      final bool isLoading = _busyAction.value == action;
      final bool isIdle = _busyAction.value == null;

      return TextButton.icon(
        onPressed: isIdle ? onPressed : null,
        icon: isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: PrimaryColor,
                  strokeWidth: 2.0,
                ),
              )
            : Icon(icon, size: 24),
        label: Text(isLoading ? loadingLabel : label),
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
          textStyle: TextStyle(fontSize: 16),
        ),
      );
    });
  }
}
