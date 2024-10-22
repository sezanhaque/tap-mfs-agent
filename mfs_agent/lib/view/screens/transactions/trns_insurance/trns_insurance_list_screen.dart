import 'package:agentapp/controller/insurance_controller.dart';
import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/repository/insurance_repo.dart';
import 'package:agentapp/data/repository/utility_bill_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/insurance/insurance_model.dart';
import 'package:agentapp/models/utility_bill_payload_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TrnsInsuranceListScreen extends StatelessWidget {
  /// Widget for Search Bar
  Widget searchBar(UtilityBillController _controller) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeaderUnderlined(
              title: "search_insurance_company_name".tr,
              textColor: COLOR_INPUT_TEXT),
          SpaceVerticalMedium(),
          FormBuilder(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ShadowedTextField(
              ctrl: _controller.searchTextController,
              keyboardType: TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z ]+$')),
              ],
              autofocus: false,
              hintText: "insurance_company_name_hint".tr,
              onChange: (text) {
                _controller.fetchUtilityListWithPayload();
              },
            ),
          ),
          SpaceVerticalMedium(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    // Get.lazyPut<InsuranceRepo>(() => InsuranceRepo(
    //       apiClient: Get.find<ApiClient>(),
    //       sharedPreferences: Get.find<SharedPreferences>(),
    //     ));

    // Get.lazyPut<InsuranceController>(() => InsuranceController(
    //       insuranceRepo: Get.find<InsuranceRepo>(),
    //       sharedPreferences: Get.find<SharedPreferences>(),
    //     ));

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
      initState: (_) async {
        // InsuranceController _controller = Get.find<InsuranceController>();
        // _controller.fetchInsuranceList();

        UtilityBillController _controller = Get.find<UtilityBillController>();
        _controller.fetchUtilityListWithPayload();
      },
      builder: (_controller) {
        return Scaffold(
          appBar: CustomAppBar(title: "insurance_bill".tr),
          body: Padding(
            padding: EdgeInsets.only(
                left: AppLeftPadding, right: AppRightPadding, top: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                searchBar(_controller),
                HeaderUnderlined(
                    title: "all_insurance_companies".tr,
                    textColor: COLOR_INPUT_TEXT),
                SpaceVerticalMedium(),
                Expanded(
                  child: Obx(() {
                    if (_controller.isLoading.value)
                      return Center(child: CircularProgressIndicator());
                    else if (_controller.utilityBillList.data.isEmpty)
                      return Center(
                          child: Text("data_not_found".tr.toUpperCase()));
                    else
                      return ListView.builder(
                          shrinkWrap: true,
                          physics: AlwaysScrollableScrollPhysics(),
                          itemCount:
                              _controller.filteredUtilityBillList.data.length,
                          itemBuilder: (context, index) {
                            UtilityBillPayloadModel _utilityCompany =
                                _controller.filteredUtilityBillList;

                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 8.0),
                              decoration: BoxDecoration(
                                border: Border.all(color: TextFieldBorderColor),
                                borderRadius: BorderRadiusSmall,
                              ),
                              child: ListTile(
                                title: Text(
                                    _utilityCompany.data[index].billerName),
                                subtitle: Text(
                                    _utilityCompany.data[index].billerCode),
                                trailing: Icon(
                                  Icons.arrow_forward,
                                  color: Colors.green,
                                ),
                                leading: CachedNetworkImage(
                                  width: Dimensions.LOGO_WIDTH,
                                  height: Dimensions.LOGO_HEIGHT,
                                  imageUrl: "",
                                  fit: BoxFit.contain,
                                  placeholder: (context, url) =>
                                      CircularProgressIndicator(),
                                  errorWidget: (context, url, error) =>
                                      Image.asset(
                                    ImageConstants.TAP_LOGO,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                onTap: () {},
                              ),
                            );
                          });
                  }),
                ),
              ],
            ),
          ),
        );
      },
    ));
  }
}
