import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/trns_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/system_utils.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/models/companyModel.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/styles.dart';
import 'package:mfs_agent/view/commonComponents/card.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/commonComponents/header_underlined.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({Key key}) : super(key: key);

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

class SubUtilitiesScreen extends StatelessWidget {
  void cardOnTap(CompanyModel company, TrnsController controller) {
    if (ImplementedBills.contains(company.description.toUpperCase())) {
      controller.selectedCompany = company;
      if (controller.selectedCompany.code == 'DPDC') {
        Get.toNamed(
            RouteHelper.getTrnsInfoInputScreen(TrnsType.DPDCPostPaid.index));
      } else if (controller.selectedCompany.code == 'DESPR') {
        Get.toNamed(
            RouteHelper.getTrnsInfoInputScreen(TrnsType.DESCOPrePaid.index));
      } else if (controller.selectedCompany.code == 'DESCO') {
        Get.toNamed(
            RouteHelper.getTrnsInfoInputScreen(TrnsType.DESCOPostPaid.index));
      }
    } else {
      // showCustomSnackBar('Coming Soon');
      showMessageDialog(
          isError: false,
          bodyContent: Column(
            children: [
              Text(
                'not_available'.tr,
              ),
              Text('coming_soon'.tr, style: robotoMedium)
            ],
          ),
          footerContent: Text(
            'back'.tr,
            style: TextStyle(
                fontSize: Dimensions.FONT_SIZE_LARGE, color: BtnTextColor),
          ),
          footerBgColor: PrimaryColor,
          bodyIcon: "assets/icons/ic_coming_soon.svg",
          footerWidgetOnTap: () {
            Get.back();
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<TrnsController>(
        initState: (_) {
          TrnsController controller = Get.find<TrnsController>();
          controller.selectedUtility = controller.utilities.firstWhere(
              (element) =>
                  element.categoryId ==
                  int.parse(Get.parameters['categoryID']));
        },
        builder: (controller) {
          return Scaffold(
            appBar:
                CustomAppBar(title: controller.selectedUtility.categoryTitle),
            //bottomNavigationBar: BottomNavBar(),
            body:
                // controller.isLoading
                //     ? Container(child: Center(child: CircularProgressIndicator()))
                //     :
                Container(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                      left: AppLeftPadding, right: AppRightPadding, top: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeaderUnderlined(
                          title: "all_organizations".tr,
                          textColor: COLOR_INPUT_TEXT),
                      SpaceVerticalMedium(),
                      ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: controller
                              .getChunks(controller.selectedUtility.itemList)
                              .length,
                          itemBuilder: (BuildContext context, int index) {
                            return Column(
                              children: [
                                Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: List<Widget>.from(controller
                                        .getChunks(controller
                                            .selectedUtility.itemList)[index]
                                        .map((CompanyModel company) {
                                      return company == null
                                          ? Container(
                                              width: (SizeConfig.screenWidth -
                                                      60) /
                                                  3,
                                              height: (SizeConfig.screenWidth -
                                                      60) /
                                                  3.6,
                                            )
                                          : GestureDetector(
                                              onTap: () {
                                                cardOnTap(company, controller);
                                              },
                                              child: GridCardUnit(
                                                cardWidth:
                                                    (SizeConfig.screenWidth -
                                                            60) /
                                                        3,
                                                cardHeight:
                                                    (SizeConfig.screenWidth -
                                                            60) /
                                                        3.6,
                                                color:
                                                    COLOR_INPUT_TEXT_BACKGROUND,
                                                cardBodyImgPath:
                                                    // ImageConstants.scan_qr,
                                                    company.iconSource,
                                                cardFooterText:
                                                    company.description,
                                              ),
                                            );
                                    }).toList())),
                                SpaceVerticalMedium()
                              ],
                            );
                          }),
                      SpaceVerticalMedium(),
                      // HeaderUnderlined(
                      //     title: "institution_bill".tr,
                      //     textColor: COLOR_INPUT_TEXT),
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
                      //           crossAxisAlignment:
                      //               CrossAxisAlignment.start,
                      //           children: [
                      //             Text(
                      //               "Power Lever: 9000",
                      //               style: TextStyle(
                      //                   fontSize: Dimensions
                      //                       .FONT_SIZE_EXTRA_SMALL),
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
