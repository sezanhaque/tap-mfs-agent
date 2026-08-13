import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../controller/fund_transfer_controller.dart';
import '../../../../helper/colors_utils.dart';
import '../../../../helper/size_config.dart';
import '../../../../helper/ui_utils.dart';
import '../../../../util/dimensions.dart';
import '../../../clonedWidgets/slide_to_confirm.dart';
import '../../../commonComponents/card.dart';
import '../../../commonComponents/custom_app_bar.dart';

class FundTransferSubmitScreen extends StatefulWidget {
  const FundTransferSubmitScreen({super.key});

  @override
  State<FundTransferSubmitScreen> createState() => _FundTransferSubmitScreen();
}

class _FundTransferSubmitScreen extends State<FundTransferSubmitScreen> {
  final FundTransferController controller = Get.find<FundTransferController>();

  /// Owned here rather than on the controller: [PinCodeTextField] disposes the
  /// controller it is handed (`autoDisposeControllers` defaults to true), so it
  /// has to be a fresh instance on every mount of this screen. It also keeps
  /// the plaintext PIN scoped to the one screen that needs it.
  final TextEditingController pinController = TextEditingController();

  @override
  void initState() {
    super.initState();

    controller.isPinValid.value = false;
  }

  Future<void> _onConfirmed() async {
    final bool succeeded = await controller.submitFundTransfer(
      pin: pinController.text,
    );

    // On success the flow navigates away; only a failure leaves the user here
    // with a stale PIN in the field.
    if (!succeeded && mounted) {
      pinController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return Scaffold(
      appBar: CustomAppBar(title: "fund_transfer".tr),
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
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
                ),
              ),
              SpaceVerticalMedium(),
              CardWrap(
                boxConstraints: BoxConstraints(minHeight: 63.0),
                cardWidth: double.maxFinite,
                color: COLOR_INPUT_TEXT_BACKGROUND,
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: controller.widgetService.transactionSummary(
                    controller,
                  ),
                ),
              ),
              SpaceVerticalMedium(),
              Obx(() => controller.widgetService.transactionInfo(controller)),
              SpaceVerticalMedium(),
              Center(child: Text("enter_your_pin_correctly".tr)),
              SpaceVerticalMedium(),
              PinCodeTextField(
                controller: pinController,
                obscureText: true,
                appContext: context,
                length: 4,
                animationType: AnimationType.fade,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(5),
                  fieldHeight: SizeConfig.screenHeight! * 0.07,
                  fieldWidth: (SizeConfig.screenWidth! - (40 + 120)) / 4,
                  activeColor: Colors.grey.withValues(alpha: .5),
                  selectedColor: PrimaryColor,
                  inactiveColor: Colors.grey.withValues(alpha: .5),
                  inactiveFillColor: Colors.white,
                  activeFillColor: Colors.white,
                  selectedFillColor: Colors.white,
                ),
                animationDuration: Duration(milliseconds: 300),
                backgroundColor: Colors.white,
                enableActiveFill: true,
                keyboardType: TextInputType.number,
                boxShadows: [ShadowMedium],
                onCompleted: (_) => controller.isPinValid.value = true,
                onChanged: (_) => controller.isPinValid.value = false,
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
          builder: (BuildContext lcontext, BoxConstraints lconstraints) => Obx(
            () => SizedBox(
              width: lconstraints.maxWidth,
              child: ConfirmationSlider(
                disabled:
                    !controller.isPinValid.value ||
                    controller.isSubmitting.value,
                text: 'slide_to_pay'.tr,
                backgroundColorEnd: Colors.green,
                onConfirmation: _onConfirmed,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
