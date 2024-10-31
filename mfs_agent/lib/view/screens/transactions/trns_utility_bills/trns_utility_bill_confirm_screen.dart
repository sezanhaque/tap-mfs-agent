import 'package:agentapp/controller/utility_bill_controller.dart';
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
class TrnsUtilityBillConfirmScreen extends StatelessWidget
    with UtilityBillDetailsWidgetMixin {
  const TrnsUtilityBillConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
        child: GetBuilder<UtilityBillController>(
      initState: (_) async {},
      builder: (_controller) {
        return Scaffold(
          appBar: CustomAppBar(title: UtilityBillService.getAppBarTitle()),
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
                          UtilityBillService.getUtilityBillInfoTitle(),
                          style: RichTextNormaStyle,
                        ),
                        SpaceVerticalMedium(),
                        horizontalLine(),
                        SpaceVerticalMedium(),
                        getUtilityBillInfo(_controller),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          bottomNavigationBar: BottomWidget(
            children: [
              Padding(
                padding: EdgeInsets.only(
                    bottom: SizeConfig.screenHeight! * FooterTextPadding),
                child: Obx(() {
                  if (_controller.isLoading.value)
                    return Center(child: CircularProgressIndicator());
                  else
                    return FooterButton(
                      title: UtilityBillService
                          .getUtilityBillInfoFooterButtonText(),
                      onPress: _controller.isLoading.value
                          ? null
                          : UtilityBillService
                              .onUtilityBillInfoNextButtonPressed,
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
