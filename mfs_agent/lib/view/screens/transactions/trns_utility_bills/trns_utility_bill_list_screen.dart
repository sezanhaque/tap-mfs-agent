import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/repository/utility_bill_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/utility_bill/utility_bill_payload_model.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:agentapp/mixins/utility_bill/utility_bill_widget_mixin.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// This is the screen that displays the list of utility bills.
class TrnsUtilityBillListScreen extends StatelessWidget
    with UtilityBillWidgetMixin {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    Get.lazyPut<UtilityBillRepo>(() => UtilityBillRepo(
          apiClient: Get.find<ApiClient>(),
          sharedPreferences: Get.find<SharedPreferences>(),
        ));

    Get.lazyPut<UtilityBillController>(() => UtilityBillController(
          utilityBillRepo: Get.find<UtilityBillRepo>(),
          sharedPreferences: Get.find<SharedPreferences>(),
        ));

    return SafeArea(
      child: GetBuilder<UtilityBillController>(
        initState: (_) {
          UtilityBillController _controller = UtilityBillController.instance;
          _controller.fetchUtilityListWithPayload();
        },
        builder: (_controller) => Scaffold(
          appBar: CustomAppBar(
              title: UtilityBillService.getAppBarTitle(
                  type: int.parse(Get.parameters['type']!))),
          body: Padding(
            padding: EdgeInsets.only(
                left: AppLeftPadding, right: AppRightPadding, top: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                searchBar(_controller),
                HeaderUnderlined(
                    title: UtilityBillService.getHeaderName(
                        type: int.parse(Get.parameters['type']!)),
                    textColor: COLOR_INPUT_TEXT),
                SpaceVerticalMedium(),
                Expanded(
                  child: Obx(() {
                    if (_controller.isLoading.value)
                      return Center(child: CircularProgressIndicator());
                    else if (_controller.filteredUtilityPayloadData.isEmpty)
                      return Center(
                          child: Text("data_not_found".tr.toUpperCase()));
                    else
                      return ListView.builder(
                          shrinkWrap: true,
                          physics: AlwaysScrollableScrollPhysics(),
                          itemCount:
                              _controller.filteredUtilityPayloadData.length,
                          itemBuilder: (context, index) {
                            UtilityPayloadData _utilityCompany =
                                _controller.filteredUtilityPayloadData[index];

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
                                  _controller.selectedUtilityCompany = _utilityCompany;
                                  Get.toNamed(RouteHelper
                                      .getTrnsUtilityBillDynamicInputScreen(
                                          int.parse(Get.parameters['type']!)));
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
