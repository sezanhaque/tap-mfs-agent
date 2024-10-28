import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/controller/utility_bill_dynamic_form_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/utility_bill_dynamic_form.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrnsUtilityBillDynamicInputScreen extends StatelessWidget {
  TrnsUtilityBillDynamicInputScreen();

  /// This function is used to create the title bar of the screen with the biller name and logo.
  ///
  /// It also includes the underline for the title bar.
  Widget _titleBarUnderline(UtilityBillController controller) {
    return Column(
      children: [
        Row(
          children: [
            CachedNetworkImage(
              width: Dimensions.LOGO_WIDTH,
              height: Dimensions.LOGO_HEIGHT,
              imageUrl: controller.selectedUtilityCompany.logo,
              placeholder: (context, url) => CircularProgressIndicator(),
              errorWidget: (context, url, error) =>
                  Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
            ),
            SpaceHorizontalMedium(),
            Expanded(
              child: Text(
                controller.selectedUtilityCompany.billerName,
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
              ),
            ),
          ],
        ),
        SpaceVerticalSmall(),
        Container(
          height: .2,
          color: SubTextColor,
        ),
      ],
    );
  }

  void onNextTap() {
    if (Get.find<UtilityBillDynamicFormController>()
        .formKey
        .currentState!
        .validate()) {}
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
        child: GetBuilder<UtilityBillController>(
      initState: (_) async {
        UtilityBillController controller = Get.find<UtilityBillController>();
        controller.selectedUtilityCompany.payload
            .sort((a, b) => a.sequence.compareTo(b.sequence));

        controller.fieldList = controller.selectedUtilityCompany.payload;
        controller.initializeFieldValues(controller.fieldList);
        controller.selectedBillUserType = BillUserType.Self.index;
      },
      builder: (controller) {
        return Scaffold(
          appBar: CustomAppBar(
              title: UtilityBillService.getAppBarTitle(
                  type: int.parse(Get.parameters['type']!))),
          body: Padding(
            padding: EdgeInsets.only(
                left: AppLeftPadding, right: AppRightPadding, top: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _titleBarUnderline(controller),
                SpaceVerticalMedium(),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(child: CircularProgressIndicator());
                    } else if (controller.fieldList.isEmpty) {
                      return Center(
                        child: Text("data_not_found".tr),
                      );
                    } else {
                      return UtilityBillDynamicForm();
                    }
                  }),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomWidget(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight! * FooterTextPadding,
                ),
                child: Obx(() {
                  return FooterButton(
                    title: "next".tr,
                    onPress: controller.isLoading.value ? null : onNextTap,
                  );
                }),
              )
            ],
          ),
        );
      },
    ));
  }
}
