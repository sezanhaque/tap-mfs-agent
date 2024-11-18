// ignore_for_file: must_be_immutable

import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/mixins/utility_bill/utility_bill_widget_mixin.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/amount_tag.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// This is the amount input screen for utility bills.
///
/// It takes the user input for the amount and displays it in a tag format.
///
/// It also displays the current balance of the user's wallet.
///
/// The user can tap on the amount tag to input the amount manually.
class TrnsUtilityBillInputAmountsScreen extends StatelessWidget
    with UtilityBillDetailsWidgetMixin {
  late final List<int> _inputAmounts;

  TrnsUtilityBillInputAmountsScreen({super.key});

  FocusNode _inputAmountFocusNode = new FocusNode();

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<UtilityBillController>(
        initState: (_) async {
          UtilityBillController _controller = UtilityBillController.instance;

          _inputAmounts =
              UtilityBillService.getInputAmounts(type: _controller.serviceType);
        },
        builder: (_controller) {
          return Scaffold(
            appBar: CustomAppBar(
                title: UtilityBillService.getAppBarTitle(
                    type: _controller.serviceType)),
            body: Padding(
              padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: AppTopPadding,
              ),
              child: Obx(
                () {
                  if (_controller.isLoading.value)
                    return Center(child: CircularProgressIndicator());
                  else
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child: GestureDetector(
                          onTap: FocusScope.of(context).unfocus,
                          child: SingleChildScrollView(
                            physics: NeverScrollableScrollPhysics(),
                            child: Column(
                              children: [
                                getHeaderInfo(
                                    title: _controller
                                        .selectedUtilityCompany.billerName,
                                    imageUrl: _controller
                                        .selectedUtilityCompany.logo),
                                SpaceVerticalMedium(),
                                GestureDetector(
                                  onTap: () =>
                                      _inputAmountFocusNode.requestFocus(),
                                  child: Container(
                                    height: 176,
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            color: RadiusColor, width: 1),
                                        borderRadius: BorderRadiusSmall),
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "৳ ",
                                                    style: TextStyle(
                                                        fontSize: Dimensions
                                                            .FONT_SIZE_EXTRA_OVER_LARGE),
                                                  ),
                                                  ConstrainedBox(
                                                    constraints: BoxConstraints(
                                                        minWidth: 10,
                                                        maxWidth: SizeConfig
                                                                .screenWidth! -
                                                            120),
                                                    child: IntrinsicWidth(
                                                      child: TextField(
                                                        // autofocus: true,
                                                        focusNode:
                                                            _inputAmountFocusNode,
                                                        maxLength: 40,
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter
                                                              .allow(RegExp(
                                                                  r'[0-9]')),
                                                        ],
                                                        controller: _controller
                                                            .inputAmountController,
                                                        style: TextStyle(
                                                            fontSize: Dimensions
                                                                .FONT_SIZE_EXTRA_OVER_LARGE),
                                                        keyboardType:
                                                            TextInputType
                                                                .number,
                                                        decoration:
                                                            new InputDecoration(
                                                          counterText: "",
                                                          prefixIconConstraints:
                                                              BoxConstraints(
                                                            minWidth: 5,
                                                            minHeight: 5,
                                                          ),
                                                          border:
                                                              InputBorder.none,
                                                          focusedBorder:
                                                              InputBorder.none,
                                                          enabledBorder:
                                                              InputBorder.none,
                                                          errorBorder:
                                                              InputBorder.none,
                                                          disabledBorder:
                                                              InputBorder.none,
                                                          contentPadding:
                                                              EdgeInsets.zero,
                                                          //hintText: "Amount",
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Text("current_balance".tr +
                                                  ": ৳${_controller.walletBalance}")
                                            ],
                                          ),
                                        ),
                                        Container(
                                          height: 43,
                                          decoration: BoxDecoration(
                                            color: Green100,
                                            // border: Border.all(color: RadiusColor, width: 1),
                                            borderRadius: BorderRadius.only(
                                                bottomLeft: Radius.circular(8),
                                                bottomRight:
                                                    Radius.circular(8)),
                                          ),
                                          child: ListView(
                                              scrollDirection: Axis.horizontal,
                                              children: [
                                                ...List.generate(
                                                    4,
                                                    (index) => Row(
                                                          children: [
                                                            SpaceHorizontalMedium(),
                                                            GestureDetector(
                                                              onTap: () {
                                                                _controller
                                                                    .inputAmountController
                                                                    .text = _inputAmounts[
                                                                        index]
                                                                    .toString();
                                                                _controller
                                                                    .update();
                                                                UtilityBillService
                                                                    .shiftCursorToLeft(
                                                                        _controller
                                                                            .inputAmountController);
                                                              },
                                                              child: AmountTag(
                                                                  amount:
                                                                      _inputAmounts[
                                                                          index]),
                                                            )
                                                          ],
                                                        )),
                                                SpaceHorizontalMedium(),
                                              ]),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ))
                      ],
                    );
                },
              ),
            ),
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight! * FooterTextPadding),
                  child: Obx(() {
                    if (_controller.isButtonLoading.value)
                      return Center(child: CircularProgressIndicator());
                    else
                      return FooterButton(
                        title:
                            UtilityBillService.getInputAmountsFooterButtonText(
                                type: _controller.serviceType),
                        onPress: _controller.isButtonLoading.value
                            ? null
                            : () =>
                                UtilityBillService.onInputScreenToSubmitScreen(
                                    type: _controller.serviceType),
                      );
                  }),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
