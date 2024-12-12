import 'package:agentapp/controller/institute_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/institute/institute_config_data_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrnsInstituteConfigDataScreen extends StatelessWidget {
  /// Widget for rendering Title section.
  /// It will render logo, Name of the Institute.
  Widget titleBarUnderline(InstituteController controller) {
    return Column(
      children: [
        Row(
          children: [
            CachedNetworkImage(
              width: Dimensions.LOGO_WIDTH,
              height: Dimensions.LOGO_HEIGHT,
              imageUrl: controller.selectedInstitute.logo!,
              placeholder: (context, url) => CircularProgressIndicator(),
              errorWidget: (context, url, error) =>
                  // Icon(Icons.error),
                  Image.asset(ImageConstants.TAP_LOGO, fit: BoxFit.contain),
            ),
            SpaceHorizontalMedium(),
            Expanded(
              child: Text(
                controller.selectedInstitute.name!,
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
              ),
            ),
          ],
        ),
        SpaceVerticalSmall(),
        Container(
          height: .2,
          color: SubTextColor,
        ),
      ],
    );
  }

  /// Widget to render Institution field list from api response.
  Widget fieldList(
      InstituteConfigDataModel dataModel, InstituteController controller) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          decoration: BoxDecoration(
            border: Border.all(color: TextFieldBorderColor),
            borderRadius: BorderRadiusSmall,
          ),
          child: ListTile(
            title: Text(dataModel.feeTypeName),
            trailing: Icon(Icons.arrow_forward, color: Colors.green),
            onTap: () {
              /// if selected institute is BKS then set selected service code
              /// This is only for BKS institute
              if (controller.selectedInstitute.code == "BKS") {
                controller.selectedServiceCode = dataModel.code;
              }
              Get.toNamed(RouteHelper.getTrnsInstituteDynamicInputScreen(),
                  arguments: [
                    {"fieldList": dataModel.fieldList}
                  ]);
            },
          ),
        ),
        SpaceVerticalSmall(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<InstituteController>(
        initState: (_) async {},
        builder: (controller) {
          return Scaffold(
              appBar: CustomAppBar(
                title: "institution_bill".tr,
              ),
              body: Padding(
                padding: EdgeInsets.only(
                    left: AppLeftPadding, right: AppRightPadding, top: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleBarUnderline(controller),
                    SpaceVerticalMedium(),
                    Expanded(
                      child: Obx(() {
                        if (controller.isLoading.value) {
                          return Center(child: CircularProgressIndicator());
                        } else if (controller
                            .instituteConfigDataModel.isEmpty) {
                          return Center(child: Text("data_not_found".tr));
                        } else {
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: BouncingScrollPhysics(),
                            itemCount:
                                controller.instituteConfigDataModel.length,
                            itemBuilder: (context, index) {
                              InstituteConfigDataModel dataModel =
                                  controller.instituteConfigDataModel[index];
                              return fieldList(dataModel, controller);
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
