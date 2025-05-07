import 'package:agentapp/controller/institute_controller.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/repository/institute_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/shadowed_text_field.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TrnsInstituteListScreen extends StatelessWidget {
  // final InstituteController controller = Get.find<InstituteController>();

  /// Function to build Search bar widget.
  Widget searchBar(InstituteController controller) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            alignment: Alignment(-1, 0),
            child: Text(
              'search_institution_name'.tr,
              textAlign: TextAlign.start,
              style: TextStyle(
                  fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                  color: COLOR_INPUT_TEXT),
            ),
          ),
          SpaceVerticalVerySmall(),
          FormBuilder(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ShadowedTextField(
              ctrl: controller.searchTextController,
              keyboardType: TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z ]+$')),
              ],
              autofocus: false,
              hintText: "institution_name_hint".tr,
              onChange: (text) {
                controller.filterInstitutes(text);
              },
            ),
          ),
          SpaceVerticalSmall(),
          Container(
            height: .2,
            color: SubTextColor,
          ),
          SpaceVerticalVerySmall(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    Get.lazyPut<InstituteRepo>(() => InstituteRepo(
        apiClient: Get.find<ApiClient>(),
        sharedPreferences: Get.find<SharedPreferences>()));

    Get.lazyPut<InstituteController>(() => InstituteController(
        instituteRepo: Get.find<InstituteRepo>(),
        sharedPreferences: Get.find<SharedPreferences>()));

    return SafeArea(
      child: GetBuilder<InstituteController>(
        initState: (_) async {
          InstituteController controller = InstituteController.instance;
          controller.fetchInstitutes();
        },
        builder: (controller) {
          return Scaffold(
              appBar: CustomAppBar(
                title: "institution_bill".tr,
              ),
              body: Padding(
                padding: EdgeInsets.only(
                    left: AppLeftPadding,
                    right: AppRightPadding,
                    top: UtilityBillTopPadding),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    searchBar(controller),
                    Expanded(
                      child: Obx(() {
                        if (controller.isLoading.value) {
                          return Center(child: CircularProgressIndicator());
                        } else if (controller.filteredInstitutes.isEmpty) {
                          return Center(child: Text("data_not_found".tr));
                        } else {
                          return ListView.builder(
                            shrinkWrap: true,
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            physics: BouncingScrollPhysics(),
                            itemCount: controller.filteredInstitutes.length,
                            itemBuilder: (context, index) {
                              var institute =
                                  controller.filteredInstitutes[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 5),
                                child: ListTile(
                                  contentPadding: EdgeInsets.all(0.0),
                                  leading: CachedNetworkImage(
                                    width: Dimensions.LOGO_WIDTH,
                                    height: Dimensions.LOGO_HEIGHT,
                                    imageUrl: institute.logo!,
                                    placeholder: (context, url) =>
                                        CircularProgressIndicator(),
                                    errorWidget: (context, url, error) =>
                                        Image.asset(ImageConstants.TAP_LOGO,
                                            fit: BoxFit.contain),
                                  ),
                                  title: Text(institute.name!),
                                  subtitle: Text(institute.code!),
                                  trailing: Icon(Icons.arrow_forward,
                                      color: Colors.green),
                                  onTap: () {
                                    controller
                                        .fetchInstitutionConfigData(institute);

                                    Get.toNamed(RouteHelper
                                        .getTrnsInstituteConfigDataScreen());
                                  },
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              );
                            },
                          );
                        }
                      }),
                    ),
                  ],
                ),
              ));
        },
      ),
    );
  }
}
