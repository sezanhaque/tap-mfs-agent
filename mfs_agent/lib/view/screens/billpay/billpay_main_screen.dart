import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/home_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/base/card.dart';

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
      child: GetBuilder<HomeController>(
        builder: (homeController) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 3,
              toolbarHeight: 60,
              title: Text(
                "বিল পেমেন্ট",
                style: TextStyle(color: SubTextColor),
              ),
              leading: Padding(
                padding: EdgeInsets.only(left: 20),
                child: Container(
                  height: getProportionateScreenHeight(70),
                  width: getProportionateScreenHeight(60),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.green,
                    size: 28,
                  ),
                ),
              ),
              actions: <Widget>[
                IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.home,
                    color: SubTextColor,
                    size: 28,
                  ),
                  onPressed: () {
                    Get.toNamed(RouteHelper.getDashboardRoute());
                  },
                ),
              ],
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
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'টপ আপ',
                        ),
                        InkWell(
                          onTap: () =>
                              Get.toNamed(RouteHelper.getNilFeesScreeenRoute()),
                          child: GridCardUnit(
                            cardWidth: (SizeConfig.screenWidth - 60) / 3,
                            color: GridColor5,
                            cardBodyImgPath: ImageConstants.nid,
                            cardFooterText: 'জাতীয় পরিচয়পত্র',
                          ),
                        ),
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'টপ আপ',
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
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'টপ আপ',
                        ),
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'টপ আপ',
                        ),
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'টপ আপ',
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
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'টপ আপ',
                        ),
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'টপ আপ',
                        ),
                        GridCardUnit(
                          cardWidth: (SizeConfig.screenWidth - 60) / 3,
                          color: GridColor5,
                          cardBodyImgPath: ImageConstants.fundtransfer,
                          cardFooterText: 'টপ আপ',
                        ),
                      ],
                    ),
                    SpaceVerticalMedium(),
                    Text(
                      "Recent Bill",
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
        borderRadius: BorderRadiousMedium,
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
                    borderRadius: BorderRadiousMedium,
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
                borderRadius: BorderRadiousMedium,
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
