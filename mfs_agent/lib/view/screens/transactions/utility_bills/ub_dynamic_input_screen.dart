import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/mixins/utility_bill/ub_widget_mixin.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/view/commonComponents/bottom_widget.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/footer_button.dart';
import 'package:agentapp/view/commonComponents/utility_bill_dynamic_form.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// This is the screen where the user can input values from the dynamic form for the utility bill.
///
/// First we get the selected utility company from the controller and then we sort the payload by sequence.
///
/// Then we initialize the field list and the field values using the selected utility company payload.
///
/// Finally, we display the dynamic form using the [UtilityBillDynamicForm] widget.
class UbDynamicInputScreen extends StatefulWidget {
  const UbDynamicInputScreen({super.key});

  @override
  State<UbDynamicInputScreen> createState() => _UbDynamicInputScreenState();
}

class _UbDynamicInputScreenState extends State<UbDynamicInputScreen>
    with UbDynamicInputWidgetMixin {
  final UtilityBillController _controller = UtilityBillController.instance;

  @override
  void initState() {
    super.initState();

    _controller.selectedUtilityCompany.payload.sort(
      (a, b) => a.sequence.compareTo(b.sequence),
    );

    _controller.fieldList = _controller.selectedUtilityCompany.payload;
    _controller.initializeFieldValues(_controller.fieldList);
    _controller.selectedBillUserType = BillUserType.Self.index;
    _controller.dynamicInputFieldValues.clear();

    // If the form contains an amountInputWidget, the surcharge field is optional
    // but must always be submitted. Default it to "0" so it is never empty.
    final hasAmountInputWidget = _controller.fieldList.any(
      (field) =>
          field.type ==
          enumToString(value: UTILITY_BILL_FIELD_TYPES.amountInputWidget),
    );
    if (hasAmountInputWidget) {
      _controller.updateFieldValue("surcharge", "0");
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<UtilityBillController>(
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(title: controller.utilityBill.appBarTitle),
            body: Padding(
              padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: AppTopPadding,
              ),
              child: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleBarUnderline(
                      title: controller.selectedUtilityCompany.billerName,
                      logo: controller.selectedUtilityCompany.logo,
                    ),
                    SpaceVerticalMedium(),
                    Expanded(
                      child: Obx(() {
                        if (controller.isLoading.value) {
                          return Center(child: CircularProgressIndicator());
                        } else if (controller.fieldList.isEmpty) {
                          return Center(child: Text("data_not_found".tr));
                        }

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
                    return controller.isButtonLoading.value
                        ? Center(child: CircularProgressIndicator())
                        : FooterButton(
                            title: "next_step".tr,
                            onPress: () => controller.onDynamicInputNextButtonPressed(),
                          );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
