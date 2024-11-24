import 'package:agentapp/controller/utility_bill_controller.dart';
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

/// This is the screen where the user can input values from the dynamic form for the utility bill.
///
/// First we get the selected utility company from the controller and then we sort the payload by sequence.
///
/// Then we initialize the field list and the field values using the selected utility company payload.
///
/// Finally, we display the dynamic form using the [UtilityBillDynamicForm] widget.
class TrnsUtilityBillDynamicInputScreen extends StatelessWidget {
  TrnsUtilityBillDynamicInputScreen();
  final UtilityBillService _utilityBillService = UtilityBillService();

  /// This function is used to create the title bar of the screen with the biller name and logo.
  ///
  /// It also includes the underline for the title bar.
  Widget _titleBarUnderline(UtilityBillController _controller) {
    return Column(
      children: [
        Row(
          children: [
            CachedNetworkImage(
              width: Dimensions.LOGO_WIDTH,
              height: Dimensions.LOGO_HEIGHT,
              imageUrl: _controller.selectedUtilityCompany.logo,
              placeholder: (context, url) => CircularProgressIndicator(),
              errorWidget: (context, url, error) =>
                  Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
            ),
            SpaceHorizontalMedium(),
            Expanded(
              child: Text(
                _controller.selectedUtilityCompany.billerName,
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
              ),
            ),
          ],
        ),
        SpaceVerticalSmall(),
        horizontalLine(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
        child: GetBuilder<UtilityBillController>(
      initState: (_) async {
        UtilityBillController _controller = UtilityBillController.instance;
        _controller.selectedUtilityCompany.payload
            .sort((a, b) => a.sequence.compareTo(b.sequence));

        _controller.fieldList = _controller.selectedUtilityCompany.payload;
        _controller.initializeFieldValues(_controller.fieldList);
        _controller.selectedBillUserType = BillUserType.Self.index;
      },
      builder: (_controller) {
        return Scaffold(
          appBar: CustomAppBar(
              title: _utilityBillService.getAppBarTitle(
                  type: _controller.serviceType)),
          body: Padding(
            padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: AppTopPadding),
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _titleBarUnderline(_controller),
                  SpaceVerticalMedium(),
                  Expanded(
                    child: Obx(() {
                      if (_controller.isLoading.value)
                        return Center(child: CircularProgressIndicator());
                      else if (_controller.fieldList.isEmpty)
                        return Center(child: Text("data_not_found".tr));

                      return UtilityBillDynamicForm();
                    }),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: BottomWidget(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight! * FooterTextPadding,
                ),
                child: Obx(() {
                  return _controller.isButtonLoading.value
                      ? Center(child: CircularProgressIndicator())
                      : FooterButton(
                          title: "next".tr,
                          onPress: _controller.onDynamicInputNextButtonPressed,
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
