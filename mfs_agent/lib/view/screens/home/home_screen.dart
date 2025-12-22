import 'package:agentapp/controller/home_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_controller.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:agentapp/view/screens/home/side_menu.dart';
import 'package:agentapp/controller/localization_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return SafeArea(
      child: GetBuilder<LocalizationController>(
        builder: (_) {
          return GetBuilder<HomeController>(
            builder: (homeController) {
              return Scaffold(
                appBar: AppBar(
                  shadowColor: Colors.grey,
                  backgroundColor: Colors.white,
                  elevation: 3,
                  toolbarHeight: 60,
                  leading: Padding(
                    padding: EdgeInsets.only(left: 20),
                    child: Container(
                      height: getProportionateScreenHeight(70),
                      width: getProportionateScreenHeight(60),
                      decoration: BoxDecoration(
                        // color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        image: DecorationImage(
                          image: AssetImage(ImageConstants.logo_tap),
                          fit: BoxFit.scaleDown,
                        ),
                      ),
                    ),
                  ),
                  actions: <Widget>[
                    IconButton(
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.format_align_right,
                        color: Color(0xFFB4B3B3),
                      ),
                      onPressed: () {
                        Navigator.push(
                      context,
                      EnterFromRight(exitPage: this, enterPage: SideMenu()),
                    );
                  },
                ),
              ],
            ),
            //bottomNavigationBar: BottomNavBar(),
            body: SingleChildScrollView(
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
                    Row(
                      children: [
                        InkWell(
                          onTap: () {
                            Get.toNamed(
                              RouteHelper.getQrCodeRoute(
                                homeController.getUserName(),
                                homeController.getUserPhoneNumber(),
                              ),
                            );
                            /*
                            todo get the data from qr reader like this
                            String data = await Get.to(QrReaderScreen());
                            print(data);*/
                          },
                          child: Ink(
                            child: Container(
                              height: 40,
                              width: 40,
                              padding: EdgeInsets.all(1.5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  //width: 1.5,
                                  color: SubTextColor,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.qr_code_2,
                                //color: PrimaryColor,
                                size: 25,
                              ),
                            ),
                          ),
                        ),
                        SpaceHorizontalSmall(),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Obx(
                                () => homeController.showBalance.value
                                    ? Obx(
                                        () => TitleText(
                                          text:
                                              "৳ ${double.parse(homeController.availableBalance.toString()).toStringAsFixed(2)}",
                                          fontSize: 22,
                                          fontHeight: 1,
                                        ),
                                      )
                                    : TitleText(
                                        text: homeController.getUserName(),
                                        fontSize: 22,
                                        fontHeight: 1,
                                      ),
                              ),
                              Obx(
                                () => TitleText(
                                  text: homeController.showBalance.value
                                      ? 'available_balance_today'.tr
                                      : 'tap_here_balance'.tr,
                                  fontSize: 14,
                                  fontHeight: 1,
                                  color: SubTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Obx(
                          () => GestureDetector(
                            child: Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage(
                                    homeController.showBalance.value
                                        ? ImageConstants.click_border
                                        : ImageConstants.click,
                                  ),
                                  fit: BoxFit.scaleDown,
                                ),
                              ),
                            ),
                            onTap: () {
                              // generatePdf()
                              homeController.viewBalance();
                            },
                          ),
                        ),
                      ],
                    ),
                    SpaceCustom(20.0, 0.0),
                    Container(height: .2, color: SubTextColor),
                    SpaceCustom(20.0, 0.0),
                    Padding(
                      padding: EdgeInsets.only(left: 15, right: 15),
                      child: GridView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: homeController.cardGridItems.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.2,
                        ),
                        itemBuilder: (context, index) {
                          final item = homeController.cardGridItems[index];
                          return GestureDetector(
                            onTap: item.onTap,
                            child: GridCardUnit(
                              color: item.color,
                              cardBodyText: item.title.tr,
                              cardBodyImgPath: item.imagePath,
                              cardHeight:
                                  ((SizeConfig.screenWidth! - 97) / 2) / 1.2,
                              cardWidth: (SizeConfig.screenWidth! - 97) / 2,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            );
          },
        );
      }),
    );
  }
}
