import 'package:agentapp/controller/utility_bill_factory_controller.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/mixins/utility_bill/utility_bill_widget_mixin.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// This is the confirmation screen for the utility bill details.
///
/// It shows the details and asks for confirmation to proceed.
///
/// If the user confirms, then it goes to the submit screen.
class UtilityBillConfirmScreen extends StatelessWidget
    with UtilityBillDetailsWidgetMixin {
  UtilityBillConfirmScreen({Key? key}) : super(key: key);

  final UtilityBillFactoryController _controller =
      UtilityBillFactoryController.instance;
  final UtilityBillService _utilityBillService = UtilityBillService();

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
        child: Scaffold(
            appBar: CustomAppBar(title: _controller.utilityBill.appBarTitle),
            body: Padding(
              padding: EdgeInsets.only(
                  left: AppLeftPadding,
                  right: AppRightPadding,
                  top: AppTopPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  getHeaderInfo(
                      title: _controller.selectedUtilityCompany.billerName,
                      imageUrl: _controller.selectedUtilityCompany.logo),
                  SpaceVerticalMedium(),
                  SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _controller.utilityBill.infoTitle,
                          style: RichTextNormaStyle,
                        ),
                        SpaceVerticalMedium(),
                        horizontalLine(),
                        SpaceVerticalMedium(),
                        Obx(() {
                          if (_controller.isLoading.value)
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.5,
                              child: Center(child: CircularProgressIndicator()),
                            );

                          return getUtilityBillInfo(
                              _controller.utilityBillSummary!);
                        }),
                      ],
                    ),
                  )
                ],
              ),
            ),
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight! * FooterTextPadding),
                  child: Obx(() {
                    return _controller.isButtonLoading.value
                        ? Center(child: CircularProgressIndicator())
                        : FooterButton(
                            title: _controller.utilityBill
                                .confirmScreenFooterButtonText(
                                    shouldGoToInputAmountsScreen: _controller
                                        .selectedUtilityCompany.customAmt),
                            onPress: _controller.isButtonLoading.value
                                ? null
                                : () => _utilityBillService
                                    .onUtilityBillInfoNextButtonPressedFactory(
                                        _controller),
                          );
                  }),
                ),
              ],
            )));
  }
}
