import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/data/repository/utility_bill_repo.dart';
import 'package:agentapp/factory/utility_bill/interfaces/i_utility_bill.dart';
import 'package:agentapp/factory/utility_bill/utility_bill_factory.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/mixins/utility_bill/ub_widget_mixin.dart';
import 'package:agentapp/models/utility_bill/ub_payload_model.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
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
class UbListScreen extends StatefulWidget {
  const UbListScreen({Key? key}) : super(key: key);

  @override
  State<UbListScreen> createState() => _UbListScreenState();
}

class _UbListScreenState extends State<UbListScreen> with UbWidgetMixin {
  late final UtilityBillController _controller;

  /// The UtilityBill object is created dynamically using the UtilityFactory
  ///
  /// It can be any type of UtilityBill object, such as Insurance, Internet etc.
  late final IUtilityBill utilityBill;

  @override
  void initState() {
    super.initState();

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
                top: UtilityBillTopPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                searchBar(_controller),
                Expanded(
                  child: Obx(
                    () {
                      if (_controller.isLoading.value)
                        return Center(child: CircularProgressIndicator());
                      else if (_controller.utilityPayloadData.isEmpty)
                        return Center(
                            child: Text("data_not_found".tr.toUpperCase()));

                      return CustomScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: BouncingScrollPhysics(),
                        slivers: [
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                UbPayloadData _utilityCompany =
                                    _controller.utilityPayloadData[index];

                                return Container(
                                  child: ListTile(
                                    contentPadding: EdgeInsets.all(0.0),
                                    shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadiusMedium),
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
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      _controller.selectedUtilityCompany =
                                          _utilityCompany;
                                      Get.toNamed(RouteHelper
                                          .getTrnsUtilityBillDynamicInputScreen());
                                    },
                                  ),
                                );
                              },
                              childCount: _controller.utilityPayloadData.length,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
