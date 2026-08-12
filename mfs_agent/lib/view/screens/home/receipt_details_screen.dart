import 'dart:developer';
import 'dart:typed_data';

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
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  final RxBool isDownloading = false.obs;
  final RxBool isSharing = false.obs;

  // Enable or disable download & share button
  final RxBool isDownloadButtonEnabled = true.obs;
  final RxBool isShareButtonEnabled = true.obs;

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

  /// On download button pressed, reuse the rendered PNG and download it.
  Future<void> _onDownloadButtonPressed({
    required ReceiptDetailsController controller,
  }) async {
    isDownloading.value = true;
    isShareButtonEnabled.value = false;

    try {
      final Uint8List bytes = await _renderReceipt(controller);
      await ImageService.saveOrSharePngBytes(
        bytes: bytes,
        fileName: fileName!,
        option: RECEIPT_DOWNLOAD_OPTION.DOWNLOAD.index,
      );
    } catch (e) {
      log("Error in downloading image: $e");
    } finally {
      isDownloading.value = false;
      isShareButtonEnabled.value = true;
    }
  }

  /// On share button pressed, reuse the rendered PNG and share it.
  Future<void> _onShareButtonPressed({
    required ReceiptDetailsController controller,
  }) async {
    isSharing.value = true;
    isDownloadButtonEnabled.value = false;

    try {
      final Uint8List bytes = await _renderReceipt(controller);
      await ImageService.saveOrSharePngBytes(
        bytes: bytes,
        fileName: fileName!,
        option: RECEIPT_DOWNLOAD_OPTION.SHARE.index,
      );
    } catch (e) {
      log("Error in sharing image: $e");
    } finally {
      isSharing.value = false;
      isDownloadButtonEnabled.value = true;
    }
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
                                        isLoading: isDownloading,
                                        isEnabled: isDownloadButtonEnabled,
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
                                        isLoading: isSharing,
                                        isEnabled: isShareButtonEnabled,
                                        onPressed: () async =>
                                            await _onShareButtonPressed(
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
  Widget _buildIconButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String loadingLabel,
    required VoidCallback onPressed,
    required RxBool isLoading,
    required RxBool isEnabled,
  }) {
    return Obx(
      () => TextButton.icon(
        onPressed: isLoading.value || !isEnabled.value ? null : onPressed,
        icon: isLoading.value
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: PrimaryColor,
                  strokeWidth: 2.0,
                ),
              )
            : Icon(icon, size: 24),
        label: Text(isLoading.value ? loadingLabel : label),
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
          textStyle: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
