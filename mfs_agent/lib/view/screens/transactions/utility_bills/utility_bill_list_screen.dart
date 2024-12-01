import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/data/repository/utility_bill_repo.dart';
import 'package:agentapp/factory/interfaces/i_utility_bill.dart';
import 'package:agentapp/factory/utility_bill_factory.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/mixins/utility_bill/utility_bill_widget_mixin.dart';
import 'package:agentapp/models/utility_bill/utility_bill_payload_model.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// This is the screen that displays the list of utility bills.
///
/// It uses the UtilityBillController to fetch the list of utility bills and display them in a list view.
///
/// The user can select a utility bill to view the details of the bill.
///
/// The user can also search for a utility bill by name or code.
///
/// This is the entry point for the UtilityBillScreen.
class UtilityBillListScreen extends StatelessWidget
    with UtilityBillWidgetMixin {
  late final UtilityBillController _controller;

  /// The UtilityBill object is created dynamically using the UtilityFactory
  ///
  /// It can be any type of UtilityBill object, such as Insurance, Internet etc.
  late final IUtilityBill utilityBill;

  UtilityBillListScreen({Key? key}) : super(key: key) {
    // Retrieve the UtilityType passed from navigation arguments
    final UTILITY_BILL_TYPE type = Get.arguments as UTILITY_BILL_TYPE;

    // Initialize the controller dynamically using the UtilityFactory
    utilityBill = UtilityBillFactory.create(type);

    // Inject controller
    _controller = Get.put(UtilityBillController(
        utilityBill: utilityBill,
        utilityBillRepo: Get.find<UtilityBillRepo>()));

    // Fetch the utility list with payload
    _controller.fetchUtilityListWithPayload();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<UtilityBillController>(
        builder: (_controller) => Scaffold(
          appBar: CustomAppBar(title: _controller.utilityBill.appBarTitle),
          body: Padding(
            padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: AppTopPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                searchBar(_controller),
                HeaderUnderlined(
                    title: _controller.utilityBill.searchBarHeaderName,
                    textColor: COLOR_INPUT_TEXT),
                SpaceVerticalMedium(),
                Expanded(
                  child: Obx(() {
                    if (_controller.isLoading.value)
                      return Center(child: CircularProgressIndicator());
                    else if (_controller.utilityPayloadData.isEmpty)
                      return Center(
                          child: Text("data_not_found".tr.toUpperCase()));

                    return ListView.builder(
                        shrinkWrap: true,
                        physics: BouncingScrollPhysics(),
                        itemCount: _controller.utilityPayloadData.length,
                        itemBuilder: (context, index) {
                          UtilityPayloadData _utilityCompany =
                              _controller.utilityPayloadData[index];

                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 8.0),
                            decoration: BoxDecoration(
                              border: Border.all(color: TextFieldBorderColor),
                              borderRadius: BorderRadiusSmall,
                            ),
                            child: ListTile(
                              title: Text(_utilityCompany.billerName),
                              subtitle: Text(_utilityCompany.billerCode),
                              trailing: Icon(
                                Icons.arrow_forward,
                                color: Colors.green,
                              ),
                              leading: CachedNetworkImage(
                                width: Dimensions.LOGO_WIDTH,
                                height: Dimensions.LOGO_HEIGHT,
                                imageUrl: _utilityCompany.logo,
                                fit: BoxFit.contain,
                                placeholder: (context, url) =>
                                    CircularProgressIndicator(),
                                errorWidget: (context, url, error) =>
                                    Image.asset(
                                  ImageConstants.TAP_LOGO,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              onTap: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                _controller.selectedUtilityCompany =
                                    _utilityCompany;
                                Get.toNamed(RouteHelper
                                    .getTrnsUtilityBillDynamicInputScreen());
                              },
                            ),
                          );
                        });
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
