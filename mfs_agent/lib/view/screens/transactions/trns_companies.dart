import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/billpay_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/models/institution_model.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/card.dart';
import 'package:mfs_agent/view/commonComponents/custom_app_bar.dart';
import 'package:mfs_agent/view/commonComponents/header_underlined.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({Key key}) : super(key: key);

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

class TrnsCompaniesScreen extends StatelessWidget {
  //bool showBalance = false;

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<TrnsController>(
        builder: (controller) {
          return Scaffold(
            appBar: CustomAppBar(
              title: "bill_payment".tr,
            ),
            //bottomNavigationBar: BottomNavBar(),
            body: Container(
              child: FutureBuilder(
                  future: controller
                      .fetchCompanies(int.parse(Get.parameters['trnsType'])),
                  builder: (context, AsyncSnapshot<dynamic> snapshot) {
                    if (snapshot.hasData) {
                      List<InstitutionModel> institutions =
                          List<InstitutionModel>.from(snapshot.data.body
                              .map((e) => InstitutionModel.fromJson(e))
                              .toList());
                      var institutionsChunks = [];
                      for (var i = 0; i < institutions.length; i += 3) {
                        institutionsChunks.add(institutions.sublist(
                            i,
                            i + 3 > institutions.length
                                ? institutions.length
                                : i + 3));
                      }
                      if (institutionsChunks[institutionsChunks.length - 1]
                              .length <
                          3) {
                        var nulls = List.generate(
                            3 -
                                institutionsChunks[
                                        institutionsChunks.length - 1]
                                    .length,
                            (index) => null);
                        institutionsChunks[institutionsChunks.length - 1]
                            .addAll(nulls);
                      }
                      return SingleChildScrollView(
                        child: Padding(
                          padding: EdgeInsets.only(
                              left: AppLeftPadding,
                              right: AppRightPadding,
                              top: 30),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              HeaderUnderlined(
                                  title: "institution_bill".tr,
                                  textColor: COLOR_INPUT_TEXT),
                              SpaceVerticalMedium(),
                              ...institutionsChunks.map((institutions) {
                                return Column(
                                  children: [
                                    Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: List<Widget>.from(institutions
                                            .map(
                                                (InstitutionModel institution) {
                                          return institution == null
                                              ? Container(
                                                  width:
                                                      (SizeConfig.screenWidth -
                                                              60) /
                                                          3,
                                                  height:
                                                      (SizeConfig.screenWidth -
                                                              60) /
                                                          3.6,
                                                )
                                              : GestureDetector(
                                                  onTap: () {
                                                    controller
                                                            .selectedInstitution =
                                                        institution;
                                                    Get.toNamed(RouteHelper
                                                        .getTrnsInfoInputScreen(
                                                            int.parse(Get
                                                                    .parameters[
                                                                'trnsType'])));
                                                  },
                                                  child: GridCardUnit(
                                                    cardWidth: (SizeConfig
                                                                .screenWidth -
                                                            60) /
                                                        3,
                                                    cardHeight: (SizeConfig
                                                                .screenWidth -
                                                            60) /
                                                        3.6,
                                                    color: GridColor5,
                                                    cardBodyImgPath:
                                                        // ImageConstants.scan_qr,
                                                        institution.iconSource,
                                                    cardFooterText:
                                                        institution.description,
                                                  ),
                                                );
                                        }).toList())),
                                    SpaceVerticalMedium()
                                  ],
                                );
                              }),
                              SpaceVerticalMedium(),
                              HeaderUnderlined(
                                  title: "institution_bill".tr,
                                  textColor: COLOR_INPUT_TEXT),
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
                                      headerIconPath:
                                          ImageConstants.fundtransfer,
                                      title: "Cool",
                                      subTitle: "Very Nice",
                                      amount: 9000.00,
                                      description: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Power Lever: 9000",
                                            style: TextStyle(
                                                fontSize: Dimensions
                                                    .FONT_SIZE_EXTRA_SMALL),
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
                      );
                    } else {
                      return Container(
                          child: Center(child: CircularProgressIndicator()));
                    }
                  }),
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
