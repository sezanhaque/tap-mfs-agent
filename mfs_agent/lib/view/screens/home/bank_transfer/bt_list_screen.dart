import 'package:agentapp/controller/bank_transfer_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/bank_transfer/bank_transfer_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BankTransferListScreen extends StatelessWidget {
  BankTransferListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GetBuilder<BankTransferController>(
        initState: (_) async {
          BankTransferController controller = BankTransferController.to;
          controller.fetchBankTransferList();
        },
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(title: "bank_transfer".tr),
            body: Padding(
              padding: EdgeInsets.only(
                  left: AppLeftPadding,
                  right: AppRightPadding,
                  top: UtilityBillTopPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    alignment: Alignment(-1, 0),
                    child: Text(
                      "add_money_from_bank".tr,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                          color: COLOR_INPUT_TEXT),
                    ),
                  ),
                  SpaceVerticalSmall(),
                  horizontalLine(),
                  SpaceVerticalSmall(),
                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading.value) {
                        return Center(
                          child: CircularProgressIndicator(),
                        );
                      } else if (controller.bankTransferList.isEmpty) {
                        return Center(
                          child: Text("data_not_found".tr.toUpperCase()),
                        );
                      } else {
                        return ListView.builder(
                          shrinkWrap: true,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          physics: BouncingScrollPhysics(),
                          itemCount: controller.bankTransferList.length,
                          itemBuilder: (context, index) {
                            BankTransferModel _bankTransfer =
                                controller.bankTransferList[index];
                            return Container(
                              child: ListTile(
                                contentPadding: EdgeInsets.all(0.0),
                                title: Text(_bankTransfer.bankName),
                                leading: CachedNetworkImage(
                                  width: Dimensions.LOGO_WIDTH,
                                  height: Dimensions.LOGO_HEIGHT,
                                  imageUrl: _bankTransfer.logo,
                                  placeholder: (context, url) =>
                                      CircularProgressIndicator(),
                                  errorWidget: (context, url, error) =>
                                      Image.asset(
                                    ImageConstants.TAP_LOGO,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                trailing: Icon(
                                  Icons.arrow_forward,
                                  color: Colors.green,
                                ),
                                onTap: () {
                                  print(
                                      "Bank Transfer Name: ${_bankTransfer.bankName}");
                                },
                              ),
                            );
                          },
                        );
                      }
                    }),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
