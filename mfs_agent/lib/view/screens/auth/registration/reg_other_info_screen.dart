import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/view/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class RegOtherInfoScreen extends StatelessWidget {
  RegOtherInfoScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<RegistrationController>(
        builder: (regController) {
          return Scaffold(
            resizeToAvoidBottomInset: true,
            bottomNavigationBar: BottomWidget(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: SizeConfig.screenHeight * FooterTextPadding),
                  child: Column(
                    children: [
                      FooterButton(
                        title: 'next'.tr,
                        onPress: () {
                          if (regController.isOtherInfoValid()) {
                            Get.toNamed(
                              RouteHelper.getRegDocumentPhotoSelectionRoute(
                                AppConstants.REG_IMAGE_TYPE_TRADE_LICENSE,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              physics: ScrollPhysics(),
              child: Container(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: AppLeftPadding,
                    right: AppRightPadding,
                    top: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CustomIconButton(
                            icon: Icons.arrow_back,
                            onPressed: () {
                              Get.back();
                            },
                          ),
                          TitleText(
                            textAlign: TextAlign.right,
                            text: 'Step 1/5',
                          )
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Text(
                        'other_info'.tr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w300,
                          //color: SubTextColor,
                        ),
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedTextField(
                        hintText: 'shop_name'.tr,
                        keyboardType: TextInputType.name,
                        onChange: (value) {
                          regController.regOtherInfo.shopName = value;
                        },
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedDropDownField(
                        value: regController.regOtherInfo.shopType,
                        width: double.infinity,
                        list: regController.getShopTypes(),
                        hintText: 'shop_type'.tr,
                        keyboardType: TextInputType.name,
                        onChange: (value) {
                          regController.regOtherInfo.shopType = value;
                        },
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedTextField(
                        hintText: 'shop_address'.tr,
                        keyboardType: TextInputType.name,
                        onChange: (value) {
                          regController.regOtherInfo.shopAddress = value;
                        },
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          ShadowedDropDownField(
                            list: regController.getDivisionList(),
                            width: (SizeConfig.screenWidth -
                                    (AppLeftPadding + AppRightPadding + 7.5)) /
                                2,
                            hintText: 'division'.tr,
                            keyboardType: TextInputType.name,
                            onChange: (value) {
                              regController.regOtherInfo.division = value;
                            },
                          ),
                          ShadowedDropDownField(
                            list: regController.getDistrictList(),
                            width: (SizeConfig.screenWidth -
                                    (AppLeftPadding + AppRightPadding + 7.5)) /
                                2,
                            hintText: 'district'.tr,
                            keyboardType: TextInputType.name,
                            onChange: (value) {
                              regController.regOtherInfo.district = value;
                            },
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedDropDownField(
                        list: regController.getUpazillaList(),
                        width: double.infinity,
                        hintText: 'upozila'.tr,
                        keyboardType: TextInputType.name,
                        onChange: (value) {
                          regController.regOtherInfo.upazilla = value;
                        },
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedDropDownField(
                        list: regController.getUnionList(),
                        width: double.infinity,
                        hintText: 'union'.tr,
                        keyboardType: TextInputType.name,
                        onChange: (value) {
                          regController.regOtherInfo.division = value;
                        },
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedTextField(
                        maxLength: 11,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        hintText: 'contact_number'.tr,
                        keyboardType: TextInputType.phone,
                        onChange: (value) {
                          regController.regOtherInfo.contactNumber = value;
                        },
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedTextField(
                        hintText: 'trade_license_number'.tr,
                        keyboardType: TextInputType.number,
                        onChange: (value) {
                          regController.regOtherInfo.tradeLicenceNumber = value;
                        },
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedTextField(
                        hintText: 'tin_number'.tr,
                        keyboardType: TextInputType.number,
                        onChange: (value) {
                          regController.regOtherInfo.tinNumber = value;
                        },
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedTextField(
                        hintText: 'email'.tr,
                        keyboardType: TextInputType.emailAddress,
                        onChange: (value) {
                          regController.regOtherInfo.email = value;
                        },
                      ),
                      SizedBox(
                        height: 15,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
