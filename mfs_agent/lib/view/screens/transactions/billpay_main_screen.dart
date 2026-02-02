import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/system_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/utility_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../services/utility_bill_service.dart';

class BillScreen extends StatefulWidget {
  const BillScreen({super.key});

  @override
  BillScreenState createState() => BillScreenState();
}

class BillScreenState extends State<BillScreen> {
  late List<Widget> gridItems;
  List<Color> gridColors = [GridColor3, Green100, GridColor1, GridColor2];
  int _gridColorIndex = 0;

  int getGridColorIndex() {
    _gridColorIndex++;
    if (_gridColorIndex > 2) {
      return ((_gridColorIndex / 3).floor() + _gridColorIndex % 3) % 3;
    }
    return _gridColorIndex % 3;
  }

  List<Widget> makeGridItems(List<UtilityModel> fetchedData) {
    _gridColorIndex = -1;
    return List<Widget>.from(
      fetchedData.map(
        (item) => GestureDetector(
          onTap: () {
            var utilityBillTypeResult =
                UtilityBillService.getUtilityBillTypeIfImplemented(
                  item.categoryTitle!,
                );

            if (ImplementedBills.contains(item.categoryTitle!.toUpperCase())) {
              Get.toNamed(RouteHelper.getSubUtilitiesScreen(item.categoryId));
            } 
            else if (utilityBillTypeResult is UTILITY_BILL_TYPE) {
              Get.toNamed(
                RouteHelper.getTrnsUtilityBillListScreen(),
                arguments: utilityBillTypeResult,
              );
            }
            // else if (UtilityBillService.implementedUtilityBills
            //     .contains(item.categoryTitle!.toUpperCase())) {
            //   Get.toNamed(RouteHelper.getTrnsUtilityBillListScreen(),
            //       arguments: UTILITY_BILL_TYPE.INTERNET);
            // }
            else {
              // showCustomSnackBar('Coming Soon');
              showMessageDialog(
                isError: false,
                bodyContent: Column(
                  children: [
                    Text('not_available'.tr, style: RichTextNormaStyle),
                    Text('coming_soon'.tr, style: RichTextBoldStyle),
                  ],
                ),
                footerContent: Text(
                  'back'.tr,
                  style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_LARGE,
                    color: BtnTextColor,
                  ),
                ),
                footerBgColor: PrimaryColor,
                bodyIcon: "assets/icons/ic_coming_soon.svg",
                footerWidgetOnTap: () {
                  Get.back();
                },
              );
            }
          },
          child: GridCardUnit(
            cardWidth: (SizeConfig.screenWidth! - 60) / 3,
            cardHeight: (SizeConfig.screenWidth! - 60) / 3.6,
            color: gridColors[getGridColorIndex()],
            cardBodyImgPath: item.categoryIconSource,
            cardFooterText: "${item.categoryTitle}",
          ),
        ),
      ),
    );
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
            appBar: CustomAppBar(title: "bill_payment".tr),
            //bottomNavigationBar: BottomNavBar(),
            body: controller.isLoading
                ? Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: AppLeftPadding,
                        right: AppRightPadding,
                        top: 30,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          controller.utilities.isNotEmpty
                              ? Column(
                                  children: [
                                    ...controller
                                        .getChunksList(
                                          makeGridItems(controller.utilities),
                                        )
                                        .map(
                                          (items) => Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: List<Widget>.from(
                                                  items.map(
                                                    (item) => item is SizedBox
                                                        ? blackGridCard()
                                                        : item,
                                                  ),
                                                ),
                                              ),
                                              SpaceVerticalMedium(),
                                            ],
                                          ),
                                        ),
                                  ],
                                )
                              : SizedBox.shrink(),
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

  const BillInfoCard({
    super.key,
    this.color,
    this.headerIconPath,
    this.date,
    this.title,
    this.subTitle,
    this.amount,
    this.description,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: EdgeInsets.all(10),
      // width: cardWidth ?? (SizeConfig.screenWidth - 90) / 2,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadiusMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconCircular(height: 25, width: 25, iconPath: headerIconPath!),
              Container(
                padding: EdgeInsets.symmetric(vertical: 3, horizontal: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadiusMedium,
                ),
                child: Text(
                  date!,
                  style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL),
                ),
              ),
            ],
          ),
          SpaceVerticalSmall(),
          Text(
            title!,
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
          ),
          Text(
            subTitle ?? "",
            style: TextStyle(fontSize: Dimensions.FONT_SIZE_DEFAULT),
          ),
          Container(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: description,
          ),
          Container(
            width: double.maxFinite,
            padding: EdgeInsets.symmetric(vertical: 3, horizontal: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadiusMedium,
            ),
            child: Center(
              child: Text(
                amount.toString(),
                style: TextStyle(fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
