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
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({Key key}) : super(key: key);

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

class BillScreen extends StatelessWidget {
  List<Color> gridColors = [GridColor3, Green100, GridColor1, GridColor2];
  int _gridColorIndex = 0;
  int getGridColorIndex() {
    _gridColorIndex++;
    _gridColorIndex = _gridColorIndex % 4;
    return _gridColorIndex;
  }

  getChunks(data) {
    var chunks = [];
    for (var i = 0; i < data.length; i += 3) {
      chunks.add(data.sublist(i, i + 3 > data.length ? data.length : i + 3));
    }
    if (chunks[chunks.length - 1].length < 3) {
      var nulls =
          List.generate(3 - chunks[chunks.length - 1].length, (index) => null);
      chunks[chunks.length - 1].addAll(nulls);
    }
    return chunks;
  }

  List<Widget> makeGridItems(List<UtilityModel> fetchedData) {
    List<Widget> grids = [];
    return grids = List<Widget>.from(fetchedData.map((item) => GestureDetector(
          onTap: () {
            if (ImplementedBills.contains(item.categoryTitle.toUpperCase())) {
              TrnsController trnsController = Get.find<TrnsController>();
              // trnsController.selectedUtility = item;
              Get.toNamed(RouteHelper.getSubUtilitiesScreen(item.categoryId));
            } else {
              showCustomSnackBar('Coming Soon');
            }
          },
          child: GridCardUnit(
            cardWidth: (SizeConfig.screenWidth - 60) / 3,
            cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
            color: gridColors[getGridColorIndex()],
            cardBodyImgPath: item.categoryIconSource,
            cardFooterText: item.categoryTitle,
          ),
        )));
  }

  List<Widget> makeStaticGridItems() {
    List<Widget> staticGridItems = [
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('NID')) {
            Get.toNamed(
                RouteHelper.getTrnsInfoInputScreen(TrnsType.NIDFees.index));
          } else {
            showCustomSnackBar('Coming Soon');
          }
        },
        child: GridCardUnit(
          cardWidth: (SizeConfig.screenWidth - 60) / 3,
          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
          color: gridColors[getGridColorIndex()],
          cardBodyImgPath: ImageConstants.nid,
          cardFooterText: 'nid'.tr,
        ),
      ),
      GestureDetector(
        onTap: () {
          if (ImplementedBills.contains('PASSPORT')) {
            Get.toNamed(
                RouteHelper.getTrnsInfoInputScreen(TrnsType.NIDFees.index));
          } else {
            showCustomSnackBar('Coming Soon');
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
            showCustomSnackBar('Coming Soon');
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
            showCustomSnackBar('Coming Soon');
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
            showCustomSnackBar('Coming Soon');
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
                          // ...makeGridItems(controller.utilities),
                          ...getChunks(List<Widget>.from(
                                  makeGridItems(controller.utilities))
                                ..addAll(makeStaticGridItems()))
                              .map((items) => Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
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
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //   crossAxisAlignment: CrossAxisAlignment.start,
                          //   children: [
                          //     GestureDetector(
                          //       onTap: () {
                          //         Get.find<TrnsController>().resetValues();
                          //         Get.toNamed(RouteHelper.getTrnsCompaniesScreen(
                          //             TrnsType.Utilities.index));
                          //       },
                          //       child: GridCardUnit(
                          //         cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          //         cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          //         color: GridColor3,
                          //         cardBodyImgPath: ImageConstants.ELECTRICITY,
                          //         cardFooterText: 'electric_bill'.tr,
                          //       ),
                          //     ),
                          //     InkWell(
                          //       onTap: () {
                          //         Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
                          //             TrnsType.NIDFees.index));
                          //       },
                          //       child: GridCardUnit(
                          //         cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          //         cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          //         color: Green100,
                          //         cardBodyImgPath: ImageConstants.nid,
                          //         cardFooterText: 'nid'.tr,
                          //       ),
                          //     ),
                          //     GridCardUnit(
                          //       cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          //       cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          //       color: GridColor5,
                          //       cardBodyImgPath: ImageConstants.fundtransfer,
                          //       cardFooterText: 'top_up'.tr,
                          //     ),
                          //   ],
                          // ),
                          // SpaceVerticalMedium(),
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //   crossAxisAlignment: CrossAxisAlignment.start,
                          //   children: [
                          //     GestureDetector(
                          //       onTap: () {
                          //         Get.toNamed(RouteHelper.getTrnsCompaniesScreen(
                          //             TrnsType.Insurance.index));
                          //       },
                          //       child: GridCardUnit(
                          //         cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          //         cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          //         color: GridColor5,
                          //         cardBodyImgPath: ImageConstants.INSURANCE,
                          //         cardFooterText: 'insurance'.tr,
                          //       ),
                          //     ),
                          //     GestureDetector(
                          //       onTap: () {
                          //         Get.find<TrnsController>().resetValues();
                          //         Get.toNamed(RouteHelper.getTrnsCompaniesScreen(
                          //             TrnsType.Institution.index));
                          //       },
                          //       child: GridCardUnit(
                          //         cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          //         cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          //         color: GridColor3,
                          //         cardBodyImgPath: ImageConstants.INSTITUTION,
                          //         cardFooterText: 'institution_bill'.tr,
                          //       ),
                          //     ),
                          //     GridCardUnit(
                          //       cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          //       cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          //       color: GridColor5,
                          //       cardBodyImgPath: ImageConstants.fundtransfer,
                          //       cardFooterText: 'top_up'.tr,
                          //     ),
                          //   ],
                          // ),
                          // SpaceVerticalMedium(),
                          //here
                          // Text(
                          //   "recent_bill".tr,
                          //   style: TextStyle(
                          //       fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                          //       color: SubTextColor),
                          // ),
                          // SpaceVerticalSmall(),
                          // Container(
                          //   height: .2,
                          //   color: SubTextColor,
                          // ),
                          // SpaceVerticalMedium(),
                          // SingleChildScrollView(
                          //   scrollDirection: Axis.horizontal,
                          //   child: Row(
                          //       children: List.generate(10, (index) {
                          //     return Padding(
                          //       padding: const EdgeInsets.only(right: 10),
                          //       child: BillInfoCard(
                          //         width: (SizeConfig.screenWidth) / 3,
                          //         date: "24 feb 2021",
                          //         color: Colors.blue,
                          //         headerIconPath: ImageConstants.fundtransfer,
                          //         title: "Cool",
                          //         subTitle: "Very Nice",
                          //         amount: 9000.00,
                          //         description: Column(
                          //           crossAxisAlignment: CrossAxisAlignment.start,
                          //           children: [
                          //             Text(
                          //               "Power Lever: 9000",
                          //               style: TextStyle(
                          //                   fontSize:
                          //                       Dimensions.FONT_SIZE_EXTRA_SMALL),
                          //             ),
                          //             Text("Race: Sayan")
                          //           ],
                          //         ),
                          //       ),
                          //     );
                          //   })),
                          // )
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
