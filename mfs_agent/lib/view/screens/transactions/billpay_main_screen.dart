import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/trns_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/system_utils.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/models/utilityModel.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/card.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';
import 'package:mfs_agent/view/commonComponents/header_underlined.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({Key key}) : super(key: key);

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

class BillScreen extends StatelessWidget {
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

  getChunks(data) {
    var chunks = [];
    for (var i = 0; i < data.length; i += 3) {
      chunks.add(data.sublist(i, i + 3 > data.length ? data.length : i + 3));
    }
    if (chunks.length > 0 && chunks[chunks.length - 1].length < 3) {
      var nulls =
          List.generate(3 - chunks[chunks.length - 1].length, (index) => null);
      chunks[chunks.length - 1].addAll(nulls);
    }
    return chunks;
  }

  List<Widget> makeGridItems(List<UtilityModel> fetchedData) {
    _gridColorIndex = -1;
    List<Widget> grids = [];
    return grids = List<Widget>.from(fetchedData.map((item) => GestureDetector(
          onTap: () {
            if (ImplementedBills.contains(item.categoryTitle.toUpperCase())) {
              Get.toNamed(RouteHelper.getSubUtilitiesScreen(item.categoryId));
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
            cardWidth: (SizeConfig.screenWidth - 60) / 3,
            cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
            color: gridColors[getGridColorIndex()],
            cardBodyImgPath: item.categoryIconSource,
            cardFooterText: "${item.categoryTitle}".toLowerCase().tr,
          ),
        )));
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
          cardWidth: (SizeConfig.screenWidth - 60) / 3,
          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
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
          cardWidth: (SizeConfig.screenWidth - 60) / 3,
          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.PASSPORT,
          cardFooterText: 'passport_fee'.tr,
        ),
      ),
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('INSURANCE')) {
            Get.toNamed(
                RouteHelper.getTrnsCompaniesScreen(TrnsType.Insurance.index));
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
          cardWidth: (SizeConfig.screenWidth - 60) / 3,
          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.INSURANCE,
          cardFooterText: 'insurance'.tr,
        ),
      ),
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('INSTITUTIONS')) {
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
          cardWidth: (SizeConfig.screenWidth - 60) / 3,
          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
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
          cardWidth: (SizeConfig.screenWidth - 60) / 3,
          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.DONATION,
          cardFooterText: 'donation'.tr,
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
        initState: (_) {
          TrnsController trnsController = Get.find<TrnsController>();
          trnsController.isLoading = true;
          trnsController.fetchUtilities();
        },
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: "bill_payment".tr,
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
                          controller.utilities.length > 0
                              ? Column(
                                  children: [
                                    HeaderUnderlined(
                                        title: "bill".tr,
                                        textColor: COLOR_INPUT_TEXT),
                                    SpaceVerticalMedium(),
                                    ...getChunks(
                                            makeGridItems(controller.utilities))
                                        .map((items) => Column(
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children:
                                                      List<Widget>.from(
                                                          items.map((item) =>
                                                              item == null
                                                                  ? Container(
                                                                      width:
                                                                          (SizeConfig.screenWidth - 60) /
                                                                              3,
                                                                      height: (SizeConfig.screenWidth -
                                                                              60) /
                                                                          3.6,
                                                                    )
                                                                  : item)),
                                                ),
                                                SpaceVerticalMedium(),
                                              ],
                                            )),
                                  ],
                                )
                              : SizedBox.shrink(),
                          HeaderUnderlined(
                              title: "fee".tr, textColor: COLOR_INPUT_TEXT),
                          SpaceVerticalMedium(),
                          ...getChunks(makeStaticGridItems())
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
                                                                .screenWidth -
                                                            60) /
                                                        3,
                                                    height: (SizeConfig
                                                                .screenWidth -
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
  final Color color;
  final String headerIconPath;
  final String date;
  final String title;
  final String subTitle;
  final double amount;
  final Widget description;
  final double width;

  const BillInfoCard(
      {Key key,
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
                iconPath: headerIconPath,
              ),
              Container(
                  padding: EdgeInsets.symmetric(vertical: 3, horizontal: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadiusMedium,
                  ),
                  child: Text(date,
                      style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL)))
            ],
          ),
          SpaceVerticalSmall(),
          Text(
            title,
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
