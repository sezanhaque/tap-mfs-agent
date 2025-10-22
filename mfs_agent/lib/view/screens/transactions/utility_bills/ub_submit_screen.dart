import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/clonedWidgets/slide_to_confirm.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../helper/app_utlis.dart';

class UbSubmitScreen extends StatefulWidget {
  const UbSubmitScreen({Key? key}) : super(key: key);

  @override
  State<UbSubmitScreen> createState() => _UbSubmitScreenState();
}

class _UbSubmitScreenState extends State<UbSubmitScreen> {
  final UtilityBillController _controller = UtilityBillController.instance;
  final UtilityBillService _utilityBillService = UtilityBillService();
  final TextEditingController pinCodeController = new TextEditingController(
    text: "",
  );

  @override
  void initState() {
    super.initState();

    _controller.isPinValid.value = false;
    pinCodeController.clear();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<UtilityBillController>(
        builder: (_controller) => Scaffold(
          appBar: CustomAppBar(title: _controller.utilityBill.appBarTitle),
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
                      child: _utilityBillService.getTransactionSummary(
                        controller: _controller,
                      ),
                    ),
                  ),
                  SpaceVerticalMedium(),
                  ..._utilityBillService.getInfoCells(
                    feesAndCharges: _controller.feesAndCharges!,
                  ),
                  SpaceVerticalMedium(),
                  Center(child: Text("enter_your_pin_correctly".tr)),
                  SpaceVerticalMedium(),
                  PinCodeTextField(
                    controller: pinCodeController,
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
                      onConfirmation: () {
                        _controller.submitUtilityBill(
                          pinCodeController: pinCodeController,
                        );
                      },
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
