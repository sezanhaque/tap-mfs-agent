import 'dart:developer';

import 'package:agentapp/controller/receipt_details_controller.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/repository/receipt_details_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/receipt_details/bill_details_model.dart';
import 'package:agentapp/models/receipt_details/billing_data_model.dart';
import 'package:agentapp/services/image_service.dart';
import 'package:agentapp/services/receipt_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReceiptDetailsScreen extends StatelessWidget {
  late final String? transactionId;
  late final String? transactionType;
  late final String? fileName;
  late final dynamic argumentData = Get.arguments;

  final ScrollController _scrollController = ScrollController();

  final RxBool isDownloading = false.obs;
  final RxBool isSharing = false.obs;

  // Enable or disable download & share button
  final RxBool isDownloadButtonEnabled = true.obs;
  final RxBool isShareButtonEnabled = true.obs;

  ReceiptDetailsScreen({super.key});

  /// On download button pressed, generate image and download it.
  Future<void> _onDownloadButtonPressed({
    required ReceiptDetailsController controller,
  }) async {
    isDownloading.value = true;
    isShareButtonEnabled.value = false;

    try {
      await ImageService.generateImageFromWidget(
        context: Get.context!,
        fileName: fileName!,
        widget: _receiptImageWidget(Get.context!, controller),
        option: RECEIPT_DOWNLOAD_OPTION.DOWNLOAD.index,
        scrollController: _scrollController,
      );
    } catch (e) {
      log("Error in downloading image: $e");
    } finally {
      isDownloading.value = false;
      isShareButtonEnabled.value = true;
    }
  }

  /// On share button pressed, generate image and share it.
  Future<void> _onShareButtonPressed({
    required ReceiptDetailsController controller,
  }) async {
    isSharing.value = true;
    isDownloadButtonEnabled.value = false;

    try {
      await ImageService.generateImageFromWidget(
        context: Get.context!,
        fileName: fileName!,
        widget: _receiptImageWidget(Get.context!, controller),
        option: RECEIPT_DOWNLOAD_OPTION.SHARE.index,
        scrollController: _scrollController,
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
                                controller: _scrollController,
                                child: _receiptImageWidget(context, controller),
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

  /// Widget to generate Image view for image generation.
  Widget _receiptImageWidget(
    BuildContext context,
    ReceiptDetailsController controller,
  ) {
    return Container(
      decoration: BoxDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context, controller),
          SpaceVerticalMedium(),
          _buildInformationSection(controller),
          Flexible(
            fit: FlexFit.loose,
            child: Image.asset(
              ImageConstants.FOOTER_PDF_PNG,
              alignment: Alignment(-1, -1),
              fit: BoxFit.fitWidth,
              width: SizeConfig.screenWidth! * 0.65,
            ),
          ),
        ],
      ),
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
          // backgroundColor: Colors.white,
          textStyle: TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  /// Build Header of the Design.
  Widget _buildHeader(
    BuildContext context,
    ReceiptDetailsController controller,
  ) {
    return Container(
      color: HeaderBackgroundColor, // Light green background
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 16.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// TAP Logo
                Image.asset(
                  ImageConstants.TAP_LOGO,
                  width: SizeConfig.screenWidth! * 0.14,
                  height: SizeConfig.screenWidth! * 0.14,
                  fit: BoxFit.contain,
                ),

                /// Vertical Line between logos & Service Logo
                controller.receiptDetailsResponseDataModel!.logo != ""
                    ? Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 5, right: 15),
                            child: Container(
                              width: 1,
                              height: SizeConfig.screenWidth! * 0.14,
                              color: HeaderFrontColor,
                            ),
                          ),

                          /// service logo
                          CachedNetworkImage(
                            width: SizeConfig.screenWidth! * 0.14,
                            height: SizeConfig.screenWidth! * 0.14,
                            fit: BoxFit.contain,
                            imageUrl: controller
                                .receiptDetailsResponseDataModel!
                                .logo ?? "",
                            placeholder: (context, url) =>
                                CircularProgressIndicator(),
                            errorWidget: (context, url, error) => Image.asset(
                              ImageConstants.TAP_LOGO,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      )
                    : SizedBox.shrink(),
                Spacer(),
                Text(
                  'money_receipt'.tr,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: HeaderFrontColor,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 4,
            color: HeaderHorizontalLine, // Deep green horizontal line
          ),
        ],
      ),
    );
  }

  /// Build Information Section dynamically.
  Widget _buildInformationSection(ReceiptDetailsController controller) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: controller.receiptDetailsResponseDataModel!.billingData!
          .map<Widget>((BillingDataModel billingDataModel) {
            return Column(
              children: [
                Column(
                  children: [
                    /// Title
                    Padding(
                      padding: const EdgeInsets.only(left: 15),
                      child: Container(
                        alignment: Alignment(-1, 0),
                        child: Text(
                          billingDataModel.title!,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 18,
                            color: COLOR_INPUT_TEXT,
                          ),
                        ),
                      ),
                    ),
                    SpaceVerticalSmall(),

                    /// Horizontal Line
                    Padding(
                      padding: const EdgeInsets.only(left: 15, right: 15),
                      child: Container(height: 1, color: SubTextColor),
                    ),
                  ],
                ),
                SpaceVerticalSmall(),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Container(
                    width: SizeConfig.screenWidth! * 5,
                    decoration: BoxDecoration(
                      color: COLOR_INPUT_TEXT_BACKGROUND,
                      border: Border.all(width: 1, color: TextFieldBorderColor),
                      borderRadius: BorderRadiusMedium,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        children: billingDataModel.billDetails!.map<Widget>((
                          BillDetailsModel billDetailsModel,
                        ) {
                          return Column(
                            children: [
                              _buildInfoRow(
                                billDetailsModel.label!,
                                billDetailsModel.value!,
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                SpaceVerticalMedium(),
              ],
            );
          })
          .toList(),
    );
  }

  /// Build Label, Value Row Widget dynamically.
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(
                color: HeaderFrontColor,
                fontSize: Dimensions.FONT_SIZE_SMALL,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ": ",
                  style: TextStyle(
                    color: SubTextColor,
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                  ),
                ),
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      color: SubTextColor,
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
