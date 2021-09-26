import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/trns_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/header_underlined.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';

class TrnsCompanyTermsScreen extends StatelessWidget {
  bool _initialized = false;

  Widget conmapyHeaderInfo(TrnsController controller) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "to".tr + ': ',
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
          ),
          SpaceHorizontalMedium(),
          Expanded(
            child: Text(
              controller.selectedCompany.description,
              style: TextStyle(color: SubTextColor),
            ),
          ),
          SpaceHorizontalMedium(),
          Container(
            child: Image.network(controller.selectedCompany.iconSource,
                height: 40, fit: BoxFit.fitHeight),
          ),
        ],
      );

  Widget getHeaderInfo(controller) {
    return conmapyHeaderInfo(controller);
  }

  bool isTermsChecked = false;
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
        child: GetBuilder<TrnsController>(initState: (_) {
      Get.find<TrnsController>().resetValues();
      Get.find<TrnsController>().isLoading = false;
      if (int.parse(Get.parameters['trnsType']) == TrnsType.NIDFees.index) {
        Get.find<TrnsController>().isLoading = true;
        Get.find<TrnsController>().fetchNidServices();
      }
    }, builder: (controller) {
      return Scaffold(
        appBar: CustomAppBar(
          title: getTrnsAppBarTitle(int.parse(Get.parameters['trnsType'])),
        ),
        body: controller.isLoading
            ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : controller.ErrorMessage != ""
                ? Text(controller.ErrorMessage)
                : Container(
                    child: Padding(
                      padding: EdgeInsets.only(
                          left: AppLeftPadding,
                          right: AppRightPadding,
                          top: 30),
                      child: FormBuilder(
                        autovalidateMode: AutovalidateMode.disabled,
                        key: controller.formKey,
                        child: Column(
                          children: [
                            getHeaderInfo(controller),
                            SpaceVerticalMedium(),
                            HeaderUnderlined(
                                title: "terms_and_conditions".tr,
                                textColor: COLOR_INPUT_TEXT),
                            SpaceVerticalMedium(),
                            Flexible(
                              child: Scrollbar(
                                isAlwaysShown: true,
                                // height: 500,
                                // scrollDirection: Axis.vertical,
                                child: SingleChildScrollView(
                                  padding: EdgeInsets.only(right: 23),
                                  child: Text(
                                    'Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed',
                                    style: TextStyle(
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SpaceVerticalSmall(),
                            FormBuilderCheckbox(
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 0.0),
                              name: 'accept_terms',
                              initialValue: isTermsChecked,
                              onChanged: (val) {
                                isTermsChecked = val;
                                controller.update();
                              },
                              title: Text(
                                "I agree to the terms & conditions.",
                                style: TextStyle(
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
        bottomNavigationBar: controller.isLoading ||
                controller.ErrorMessage != ""
            ? SizedBox.shrink()
            : BottomWidget(
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                        bottom: SizeConfig.screenHeight * FooterTextPadding),
                    child: FooterButton(
                        title: 'next'.tr,
                        onPress: isTermsChecked
                            ? () => Get.toNamed(
                                RouteHelper.getTrnsInfoInputScreen(
                                    int.parse(Get.parameters['trnsType'])))
                            : null),
                  ),
                ],
              ),
      );
    }));
  }
}
