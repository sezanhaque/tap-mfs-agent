import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/repository/utility_bill_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/system_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/companyModel.dart';
import 'package:agentapp/services/utility_bill_service.dart';
import 'package:agentapp/util/app_enums.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({Key key}) : super(key: key);

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

class FeesScreen extends StatelessWidget {
  // List<Color> gridColors = [GridColor3, Green100, GridColor1, GridColor2];
  List<Color> gridColors = [GridColor3, Green100, GridColor1, GridColor2];
  int _gridColorIndex = 0;
  int getGridColorIndex() {
    _gridColorIndex++;
    if (_gridColorIndex > 2) {
      var newv = ((_gridColorIndex / 3).floor() + _gridColorIndex % 3) % 3;
      return newv;
    }
    // _gridColorIndex = _gridColorIndex % 4;
    return _gridColorIndex % 3;
  }

  List<Widget> makeStaticGridItems() {
    _gridColorIndex = -1;
    List<Widget> staticGridItems = [
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('NID')) {
            Get.toNamed(
                RouteHelper.getTrnsInfoInputScreen(TrnsType.NIDFees.index));
          } else {
            // showCustomSnackBar('Coming Soon');
            showMessageDialog(
                isError: false,
                bodyContent: Column(
                  children: [
                    Text('not_available'.tr, style: RichTextNormaStyle),
                    Text('coming_soon'.tr, style: RichTextBoldStyle)
                  ],
                ),
                footerContent: Text(
                  'back'.tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      color: BtnTextColor),
                ),
                footerBgColor: PrimaryColor,
                bodyIcon: "assets/icons/ic_coming_soon.svg",
                footerWidgetOnTap: () {
                  Get.back();
                });
          }
        },
        child: GridCardUnit(
          cardWidth: (SizeConfig.screenWidth! - 60) / 3,
          cardHeight: (SizeConfig.screenWidth! - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.nidSvg,
          cardFooterText: 'nid'.tr,
        ),
      ),
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('PASSPORT')) {
            Get.toNamed(
                RouteHelper.getTrnsInfoInputScreen(TrnsType.NIDFees.index));
          } else {
            // showCustomSnackBar('Coming Soon');
            showMessageDialog(
                isError: false,
                bodyContent: Column(
                  children: [
                    Text('not_available'.tr, style: RichTextNormaStyle),
                    Text('coming_soon'.tr, style: RichTextBoldStyle)
                  ],
                ),
                footerContent: Text(
                  'back'.tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      color: BtnTextColor),
                ),
                footerBgColor: PrimaryColor,
                bodyIcon: "assets/icons/ic_coming_soon.svg",
                footerWidgetOnTap: () {
                  Get.back();
                });
          }
        },
        child: GridCardUnit(
          cardWidth: (SizeConfig.screenWidth! - 60) / 3,
          cardHeight: (SizeConfig.screenWidth! - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.PASSPORT,
          cardFooterText: 'passport_fee'.tr,
        ),
      ),
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('INSURANCE')) {
            // Get.toNamed(RouteHelper.getTrnsUtilityBillListScreen(
            //     TrnsType.Insurance.index));
            Get.toNamed(
                RouteHelper.getTrnsCompaniesScreen(TrnsType.Insurance.index));
          }
          // if (UtilityBillService.implementedUtilityBills
          //     .contains("INSURANCE")) {
          //   Get.toNamed(RouteHelper.getTrnsUtilityBillListScreen(),
          //       arguments: UTILITY_BILL_TYPE.INSURANCE);
          // }
          else {
            showMessageDialog(
                isError: false,
                bodyContent: Column(
                  children: [
                    Text('not_available'.tr, style: RichTextNormaStyle),
                    Text('coming_soon'.tr, style: RichTextBoldStyle)
                  ],
                ),
                footerContent: Text(
                  'back'.tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      color: BtnTextColor),
                ),
                footerBgColor: PrimaryColor,
                bodyIcon: "assets/icons/ic_coming_soon.svg",
                footerWidgetOnTap: () {
                  Get.back();
                });
          }
        },
        child: GridCardUnit(
          cardWidth: (SizeConfig.screenWidth! - 60) / 3,
          cardHeight: (SizeConfig.screenWidth! - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.INSURANCE,
          cardFooterText: 'insurance'.tr,
        ),
      ),
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('INSTITUTIONS')) {
            // Get.find<TrnsController>().resetValues();
            // Get.toNamed(
            //     RouteHelper.getTrnsCompaniesScreen(TrnsType.Institution.index));

            Get.toNamed(RouteHelper.getTrnsInstituteListScreen());
          } else {
            // showCustomSnackBar('Coming Soon');
            showMessageDialog(
                isError: false,
                bodyContent: Column(
                  children: [
                    Text('not_available'.tr, style: RichTextNormaStyle),
                    Text('coming_soon'.tr, style: RichTextBoldStyle)
                  ],
                ),
                footerContent: Text(
                  'back'.tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      color: BtnTextColor),
                ),
                footerBgColor: PrimaryColor,
                bodyIcon: "assets/icons/ic_coming_soon.svg",
                footerWidgetOnTap: () {
                  Get.back();
                });
          }
        },
        child: GridCardUnit(
          cardWidth: (SizeConfig.screenWidth! - 60) / 3,
          cardHeight: (SizeConfig.screenWidth! - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.INSTITUTION,
          cardFooterText: 'institution_bill'.tr,
        ),
      ),
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('DONATION')) {
            Get.find<TrnsController>().resetValues();
            Get.toNamed(
                RouteHelper.getTrnsCompaniesScreen(TrnsType.Institution.index));
          } else {
            // showCustomSnackBar('Coming Soon');
            showMessageDialog(
                isError: false,
                bodyContent: Column(
                  children: [
                    Text('not_available'.tr, style: RichTextNormaStyle),
                    Text('coming_soon'.tr, style: RichTextBoldStyle)
                  ],
                ),
                footerContent: Text(
                  'back'.tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      color: BtnTextColor),
                ),
                footerBgColor: PrimaryColor,
                bodyIcon: "assets/icons/ic_coming_soon.svg",
                footerWidgetOnTap: () {
                  Get.back();
                });
          }
        },
        child: GridCardUnit(
          cardWidth: (SizeConfig.screenWidth! - 60) / 3,
          cardHeight: (SizeConfig.screenWidth! - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.DONATION,
          cardFooterText: 'donation'.tr,
        ),
      ),
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('LNTXE')) {
            Get.find<TrnsController>().resetValues();
            Get.find<TrnsController>().selectedCompany = new CompanyModel(
                code: "LNTXE",
                description: "LNTXE".tr,
                iconSource: ImageConstants.LNTXE);
            Get.toNamed(
                RouteHelper.getTrnsInfoInputScreen(TrnsType.LNTXE.index));
          } else {
            // showCustomSnackBar('Coming Soon');
            showMessageDialog(
                isError: false,
                bodyContent: Column(
                  children: [
                    Text('not_available'.tr, style: RichTextNormaStyle),
                    Text('coming_soon'.tr, style: RichTextBoldStyle)
                  ],
                ),
                footerContent: Text(
                  'back'.tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      color: BtnTextColor),
                ),
                footerBgColor: PrimaryColor,
                bodyIcon: "assets/icons/ic_coming_soon.svg",
                footerWidgetOnTap: () {
                  Get.back();
                });
          }
        },
        child: GridCardUnit(
          cardWidth: (SizeConfig.screenWidth! - 60) / 3,
          cardHeight: (SizeConfig.screenWidth! - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.LNTXE,
          cardFooterText: 'LNTXE'.tr,
        ),
      ),
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('ARMY_RECRUITMENT')) {
            Get.toNamed(RouteHelper.getArmyRecruitmentFeesListScreenRoute());
          } else {
            // showCustomSnackBar('Coming Soon');
            showMessageDialog(
                isError: false,
                bodyContent: Column(
                  children: [
                    Text('not_available'.tr, style: RichTextNormaStyle),
                    Text('coming_soon'.tr, style: RichTextBoldStyle)
                  ],
                ),
                footerContent: Text(
                  'back'.tr,
                  style: TextStyle(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      color: BtnTextColor),
                ),
                footerBgColor: PrimaryColor,
                bodyIcon: "assets/icons/ic_coming_soon.svg",
                footerWidgetOnTap: () {
                  Get.back();
                });
          }
        },
        child: GridCardUnit(
          cardWidth: (SizeConfig.screenWidth! - 60) / 3,
          cardHeight: (SizeConfig.screenWidth! - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.ARMY_RECRUITMENT,
          cardFooterText: 'recruitment'.tr,
        ),
      )
    ];
    return staticGridItems;
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<TrnsController>(
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: "fees_payment".tr,
            ),
            //bottomNavigationBar: BottomNavBar(),
            body: controller.isLoading
                ? Container(child: Center(child: CircularProgressIndicator()))
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.only(
                          left: AppLeftPadding,
                          right: AppRightPadding,
                          top: 30),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HeaderUnderlined(
                          //     title: "fees".tr, textColor: COLOR_INPUT_TEXT),
                          // SpaceVerticalMedium(),
                          ...controller
                              .getChunksList(makeStaticGridItems())
                              .map((items) => Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: List<Widget>.from(
                                            items.map((item) => item == null
                                                ? Container(
                                                    width: (SizeConfig
                                                                .screenWidth! -
                                                            60) /
                                                        3,
                                                    height: (SizeConfig
                                                                .screenWidth! -
                                                            60) /
                                                        3.6,
                                                  )
                                                : item)),
                                      ),
                                      SpaceVerticalMedium(),
                                    ],
                                  )),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class BillInfoCard extends StatelessWidget {
  final Color? color;
  final String? headerIconPath;
  final String? date;
  final String? title;
  final String? subTitle;
  final double? amount;
  final Widget? description;
  final double? width;

  const BillInfoCard(
      {Key? key,
      this.color,
      this.headerIconPath,
      this.date,
      this.title,
      this.subTitle,
      this.amount,
      this.description,
      this.width})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(
      width: width,
      padding: EdgeInsets.all(10),
      // width: cardWidth ?? (SizeConfig.screenWidth - 90) / 2,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadiusMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconCircular(
                height: 25,
                width: 25,
                iconPath: headerIconPath!,
              ),
              Container(
                  padding: EdgeInsets.symmetric(vertical: 3, horizontal: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadiusMedium,
                  ),
                  child: Text(date!,
                      style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL)))
            ],
          ),
          SpaceVerticalSmall(),
          Text(
            title!,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
          ),
          Text(subTitle ?? "",
              style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT)),
          Container(
              padding: EdgeInsets.symmetric(vertical: 15), child: description),
          Container(
              width: double.maxFinite,
              padding: EdgeInsets.symmetric(vertical: 3, horizontal: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadiusMedium,
              ),
              child: Center(
                child: Text(amount.toString(),
                    style:
                        TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE)),
              ))
        ],
      ),
    );
  }
}
