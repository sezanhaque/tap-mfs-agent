import 'package:agentapp/controller/trns_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/system_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/models/companyModel.dart';
import 'package:agentapp/models/utilityModel.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/styles.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/header_underlined.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

class SubUtilitiesScreen extends StatelessWidget {
  void cardOnTap(CompanyModel company, TrnsController controller) {
    if (ImplementedBills.contains(company.code.toUpperCase())) {
      controller.selectedCompany = company;
      if (controller.selectedCompany.code == 'DPDC') {
        Get.toNamed(
            RouteHelper.getTrnsInfoInputScreen(TrnsType.DPDCPostPaid.index));
      } else if (controller.selectedCompany.code == 'DESPR') {
        Get.toNamed(
            RouteHelper.getTrnsInfoInputScreen(TrnsType.DESCOPrePaid.index));
        // Get.toNamed(
        //     RouteHelper.getTrnsInfoInputScreen(TrnsType.DPDCPrePaid.index));
      } else if (controller.selectedCompany.code == 'DPDCPR') {
        Get.toNamed(
            RouteHelper.getTrnsInfoInputScreen(TrnsType.DPDCPrePaid.index));
      } else if (controller.selectedCompany.code == 'DESCO') {
        Get.toNamed(
            RouteHelper.getTrnsInfoInputScreen(TrnsType.DESCOPostPaid.index));
      } else if (controller.selectedCompany.code == 'NESPR') {
        Get.toNamed(
            RouteHelper.getTrnsInfoInputScreen(TrnsType.NESCOPrepaid.index));
      } else if (controller.selectedCompany.code == 'NESCO') {
        Get.toNamed(
            RouteHelper.getTrnsInfoInputScreen(TrnsType.NESCOPostpaid.index));
      } else if (controller.selectedCompany.code == 'REBPR') {
        Get.toNamed(RouteHelper.getREBPrepaidRoute(TrnsType.REBPrepaid.index));
      } else if (controller.selectedCompany.code == 'REBPO') {
        Get.toNamed(
            RouteHelper.getTrnsInfoInputScreen(TrnsType.REBPostpaid.index));
      } else if (controller.selectedCompany.code == 'WASADE') {
        Get.toNamed(RouteHelper.getTrnsInfoInputScreen(TrnsType.WASADE.index));
      } else if (controller.selectedCompany.code == 'WASAKE') {
        Get.toNamed(RouteHelper.getTrnsInfoInputScreen(TrnsType.WASAKE.index));
      } else if (controller.selectedCompany.code == 'BAKHRE') {
        Get.toNamed(RouteHelper.getTrnsInfoInputScreen(TrnsType.BAKHRE.index));
      } else if (controller.selectedCompany.code == 'WZPDCE') {
        Get.toNamed(RouteHelper.getTrnsInfoInputScreen(TrnsType.WZPDCE.index));
      } else if (controller.selectedCompany.code == 'JALGE') {
        Get.toNamed(RouteHelper.getTrnsInfoInputScreen(TrnsType.JALGE.index));
      } else if (controller.selectedCompany.code == 'PASGE') {
        Get.toNamed(RouteHelper.getTrnsInfoInputScreen(TrnsType.PASGE.index));
      } else if (controller.selectedCompany.code == 'LNTXE') {
        Get.toNamed(RouteHelper.getTrnsInfoInputScreen(TrnsType.LNTXE.index));
      } else if (controller.selectedCompany.code == 'BPDBPR') {
        Get.toNamed(RouteHelper.getTrnsInfoInputScreen(TrnsType.BPDBPR.index));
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
          if (controller.selectedUtility != null &&
              controller.selectedUtility.itemList.isNotEmpty &&
              controller.selectedUtility.categoryId == 1) {
            controller.selectedUtility.itemList.removeLast();
            controller.selectedUtility.itemList.removeLast();
            controller.selectedUtility.itemList.removeLast();
          }
          controller.selectedUtility = controller.utilities.firstWhere(
              (element) =>
                  element.categoryId ==
                  int.parse(Get.parameters['categoryID']));
          if (controller.selectedUtility.categoryId == 1) {
            CompanyModel DPDCPR = new CompanyModel(
                code: "DPDCPR",
                iconSource:
                    "https://upload.wikimedia.org/wikipedia/bn/e/e9/%E0%A6%A2%E0%A6%BE%E0%A6%95%E0%A6%BE_%E0%A6%AA%E0%A6%BE%E0%A6%93%E0%A6%AF%E0%A6%BC%E0%A6%BE%E0%A6%B0_%E0%A6%A1%E0%A6%BF%E0%A6%B8%E0%A7%8D%E0%A6%9F%E0%A7%8D%E0%A6%B0%E0%A6%BF%E0%A6%AC%E0%A6%BF%E0%A6%89%E0%A6%B6%E0%A6%A8_%E0%A6%95%E0%A7%8B%E0%A6%AE%E0%A7%8D%E0%A6%AA%E0%A6%BE%E0%A6%A8%E0%A6%BF_%E0%A6%B2%E0%A6%BF%E0%A6%AE%E0%A6%BF%E0%A6%9F%E0%A7%87%E0%A6%A1_%E0%A6%B2%E0%A7%8B%E0%A6%97%E0%A7%8B.png?20200916074531",
                description: "DPDC_Prepaid".tr);

            CompanyModel BPDBPR = new CompanyModel(
                code: "BPDBPR",
                iconSource:
                    "https://api.bdkepler.com/images/biller-icon/BPDB.jpg",
                description: "BPDB_Prepaid".tr);

            CompanyModel REBPostpaid = new CompanyModel(
                code: "REBPO",
                iconSource:
                    "https://mwstaging.tadlbd.com/images/biller-icon/REB.png",
                description: "REBPostpaid".tr);

            controller.selectedUtility.itemList.add(DPDCPR);
            controller.selectedUtility.itemList.add(BPDBPR);
            controller.selectedUtility.itemList.add(REBPostpaid);
          }
        },
        builder: (controller) {
          return Scaffold(
            appBar:
                CustomAppBar(title: controller.selectedUtility.categoryTitle),
            body: Container(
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
