import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/billpay_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/card.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/screens/transactions/trns_helper.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({Key key}) : super(key: key);

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

class BillScreen extends StatelessWidget {
  //bool showBalance = false;

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<TrnsController>(
        builder: (billController) {
          return Scaffold(
            appBar: CustomAppBar(
              title: "bill_payment".tr,
            ),
            //bottomNavigationBar: BottomNavBar(),
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                    left: AppLeftPadding, right: AppRightPadding, top: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'top_up'.tr,
                        ),
                        InkWell(
                          onTap: () {
                            billController.setBillType(TrnsType.NIDFees.index);
                            Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
                                TrnsType.NIDFees.index));
                          },
                          child: GridCardUnit(
                            cardWidth: (SizeConfig.screenWidth - 60) / 3,
                            cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                            color: GridColor5,
                            cardBodyImgPath: ImageConstants.nid,
                            cardFooterText: 'nid'.tr,
                          ),
                        ),
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'top_up'.tr,
                        ),
                      ],
                    ),
                    SpaceVerticalMedium(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'top_up'.tr,
                        ),
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'top_up'.tr,
                        ),
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'top_up'.tr,
                        ),
                      ],
                    ),
                    SpaceVerticalMedium(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'top_up'.tr,
                        ),
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'top_up'.tr,
                        ),
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          cardHeight: (SizeConfig.screenWidth - 60) / 3.6,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'top_up'.tr,
                        ),
                      ],
                    ),
                    SpaceVerticalMedium(),
                    Text(
                      "recent_bill".tr,
                      style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                          color: SubTextColor),
                    ),
                    SpaceVerticalSmall(),
                    Container(
                      height: .2,
                      color: SubTextColor,
                    ),
                    SpaceVerticalMedium(),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                          children: List.generate(10, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: BillInfoCard(
                            width: (SizeConfig.screenWidth) / 3,
                            date: "24 feb 2021",
                            color: Colors.blue,
                            headerIconPath: ImageConstants.fundtransfer,
                            title: "Cool",
                            subTitle: "Very Nice",
                            amount: 9000.00,
                            description: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Power Lever: 9000",
                                  style: TextStyle(
                                      fontSize:
                                          Dimensions.FONT_SIZE_EXTRA_SMALL),
                                ),
                                Text("Race: Sayan")
                              ],
                            ),
                          ),
                        );
                      })),
                    )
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
