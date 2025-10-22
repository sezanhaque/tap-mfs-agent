import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../controller/army_recrt_fees_controller.dart';
import '../../../../helper/app_utlis.dart';
import '../../../../helper/colors_utils.dart';
import '../../../../helper/size_config.dart';
import '../../../../helper/ui_utils.dart';
import '../../../../services/army_recrt_widget_service.dart';
import '../../../../util/dimensions.dart';
import '../../../clonedWidgets/slide_to_confirm.dart';
import '../../../commonComponents/card.dart';
import '../../../commonComponents/custom_app_bar.dart';

class ArmyRecrtFeesSubmitScreen extends StatefulWidget {
  const ArmyRecrtFeesSubmitScreen({super.key});

  @override
  State<ArmyRecrtFeesSubmitScreen> createState() =>
      _ArmyRecrtFeesSubmitScreenState();
}

class _ArmyRecrtFeesSubmitScreenState extends State<ArmyRecrtFeesSubmitScreen> {
  final ArmyRecrtWidgetService _widgetService = ArmyRecrtWidgetService();

  final TextEditingController _pinController = new TextEditingController(
    text: '',
  );

  @override
  void initState() {
    super.initState();

    _pinController.clear();
    ArmyRecrtFeesController.to.isPinValid.value = false;
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<ArmyRecrtFeesController>(
        builder: (_controller) => Scaffold(
          appBar: CustomAppBar(title: "recruitment".tr),
          body: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: AppTopPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      "transaction_summary".tr,
                      style: TextStyle(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                      ),
                    ),
                  ),
                  SpaceVerticalMedium(),
                  CardWrap(
                    boxConstraints: new BoxConstraints(minHeight: 63.0),
                    cardWidth: double.maxFinite,
                    color: COLOR_INPUT_TEXT_BACKGROUND,
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: _widgetService.getTransactionSummary(
                        controller: _controller,
                      ),
                    ),
                  ),
                  SpaceVerticalMedium(),
                  ..._widgetService.getTransactionInfoCells(
                    controller: _controller,
                  ),
                  SpaceVerticalMedium(),
                  Center(child: Text("enter_your_pin_correctly".tr)),
                  SpaceVerticalMedium(),
                  PinCodeTextField(
                    controller: _pinController,
                    obscureText: true,
                    appContext: context,
                    length: 4,
                    animationType: AnimationType.fade,
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      borderRadius: BorderRadius.circular(5),
                      fieldHeight: SizeConfig.screenHeight! * 0.07,
                      fieldWidth: (SizeConfig.screenWidth! - (40 + 120)) / 4,
                      activeColor: Colors.grey.withOpacity(.5),
                      selectedColor: PrimaryColor,
                      inactiveColor: Colors.grey.withOpacity(.5),
                      inactiveFillColor: Colors.white,
                      activeFillColor: Colors.white,
                      selectedFillColor: Colors.white,
                    ),
                    animationDuration: Duration(milliseconds: 300),
                    backgroundColor: Colors.white,
                    enableActiveFill: true,
                    keyboardType: TextInputType.number,
                    boxShadows: [ShadowMedium],
                    onCompleted: (v) {
                      print("Pin Input Completed");
                      _controller.isPinValid.value = true;
                      _controller.update();
                    },
                    onChanged: (value) {
                      print("Pin Input Changed: $value");
                      _controller.isPinValid.value = false;
                    },
                    beforeTextPaste: (text) => false,
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.only(
              left: AppLeftPadding,
              right: AppRightPadding,
              bottom: SizeConfig.screenHeight! * FooterTextPadding,
            ),
            child: LayoutBuilder(
              builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
                  Container(
                    width: lconstraints.maxWidth,
                    decoration: BoxDecoration(
                      // shape: BoxShape.circle,
                      borderRadius: BorderRadius.all(Radius.circular(100)),
                    ),
                    child: ConfirmationSlider(
                      disabled: !_controller.isPinValid.value,
                      text: 'slide_to_pay'.tr,
                      backgroundColorEnd: Colors.green,
                      onConfirmation: () =>
                          _controller.payBill(pin: _pinController.text),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
