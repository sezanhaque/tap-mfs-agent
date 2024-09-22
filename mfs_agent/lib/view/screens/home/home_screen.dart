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
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({Key key}) : super(key: key);

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

class HomeScreen extends StatelessWidget {
  //bool showBalance = false;
  // generatePdf() async {
  //   pw.Widget pdfcontent = pw.Text('content');
  //   generateReceiptPdf(pdfcontent);
  // }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<HomeController>(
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
                // IconButton(
                //   padding: EdgeInsets.zero,
                //   icon: Icon(
                //     Icons.notifications_none,
                //     color: PrimaryColor,
                //   ),
                //   onPressed: () {
                //     Get.toNamed(RouteHelper.getNotificationRoute());
                //     //Get.toNamed(RouteHelper.getBillpayMainScreeenRoute());
                //   },
                // ),
                IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.format_align_right,
                    color: Color(0xFFB4B3B3),
                  ),
                  onPressed: () {
                    Navigator.push(context,
                        EnterFromRight(exitPage: this, enterPage: SideMenu()));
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
                      children: [
                        InkWell(
                          onTap: () {
                            Get.toNamed(RouteHelper.getQrCodeRoute(
                                homeController.getUserName(),
                                homeController.getUserPhoneNumber()));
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
                              Obx(() => homeController.showBalance.value
                                  ? Obx(() => TitleText(
                                        text:
                                            "৳ ${double.parse(homeController.availableBalance.toString()).toStringAsFixed(2)}",
                                        fontSize: 22,
                                        fontHeight: 1,
                                      ))
                                  : TitleText(
                                      text: homeController.getUserName(),
                                      fontSize: 22,
                                      fontHeight: 1,
                                    )),
                              Obx(() => TitleText(
                                    text: homeController.showBalance.value
                                        ? 'available_balance_today'.tr
                                        : 'tap_here_balance'.tr,
                                    fontSize: 14,
                                    fontHeight: 1,
                                    color: SubTextColor,
                                  )),
                              // TitleText(
                              //   text: homeController.showBalance.value
                              //       ? 'আজকের উত্তোলনযোগ্য ব্যালেন্স'
                              //       : 'ব্যালেন্স চেক করতে এখানে ট্যাপ করুন',
                              //   fontSize: 14,
                              //   fontHeight: 1,
                              //   color: SubTextColor,
                              // ),
                            ],
                          ),
                        ),
                        Obx(() => GestureDetector(
                              child: Container(
                                height: 40,
                                width: 40,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                      image: AssetImage(
                                          homeController.showBalance.value
                                              ? ImageConstants.click_border
                                              : ImageConstants.click),
                                      fit: BoxFit.scaleDown),
                                ),
                              ),
                              onTap: () {
                                // generatePdf()
                                homeController.viewBalance();
                              },
                            )),
                      ],
                    ),
                    SpaceCustoom(20.0, 0.0),
                    Container(
                      height: .2,
                      color: SubTextColor,
                    ),
                    SpaceCustoom(20.0, 0.0),
                    // GridRow(
                    //   text1: 'customer_registration'.tr,
                    //   text2: 'cash_in'.tr,
                    //   color1: GridColor1,
                    //   color2: GridColor2,
                    //   path1: ImageConstants.customer_reg,
                    //   path2: ImageConstants.cashin,
                    //   onTap1: () {
                    //     Get.toNamed(
                    //       RouteHelper.getCustomerRegMobileNumberRoute(),
                    //     );
                    //   },
                    //   onTap2: () {
                    //     Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
                    //         TrnsType.CashIn.index));
                    //   },
                    // ),
                    // SizedBox(
                    //   height: 20,
                    // ),
                    // GridRow(
                    //   text1: 'b2b'.tr,
                    //   text2: 'bill_pay'.tr,
                    //   color1: GridColor3,
                    //   color2: GridColor4,
                    //   path1: ImageConstants.b2b,
                    //   path2: ImageConstants.bill_pay,
                    //   onTap1: () {
                    //     Get.toNamed(RouteHelper.getB2bTypesScreen());
                    //   },
                    //   onTap2: () {
                    //     Get.toNamed(RouteHelper.getBillpayMainScreeenRoute());
                    //   },
                    //   // onTap2: () {
                    //   //   showMessageDialog(
                    //   //       isError: false,
                    //   //       bodyContent: Column(
                    //   //         children: [
                    //   //           Text(
                    //   //             'not_available'.tr,
                    //   //           ),
                    //   //           Text('coming_soon'.tr, style: robotoMedium)
                    //   //         ],
                    //   //       ),
                    //   //       footerContent: Text(
                    //   //         'back'.tr,
                    //   //         style: TextStyle(
                    //   //             fontSize: Dimensions.FONT_SIZE_LARGE,
                    //   //             color: BtnTextColor),
                    //   //       ),
                    //   //       footerBgColor: PrimaryColor,
                    //   //       bodyIcon: "assets/icons/ic_coming_soon.svg",
                    //   //       footerWidgetOnTap: () {
                    //   //         Get.back();
                    //   //       });
                    //   // },
                    // ),
                    // SizedBox(
                    //   height: 20,
                    // ),

                    Padding(
                      padding: EdgeInsets.only(
                          left: HomeLeftPadding, right: HomeRightPadding),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(
                                RouteHelper.getCustomerRegMobileNumberRoute(),
                              );
                              // Get.offNamed(
                              //   RouteHelper.getCustomerRegNidCameraRoute(
                              //     AppConstants.REG_IMAGE_TYPE_NID_FRONT,
                              //   ),
                              // );
                            },
                            child: GridCardUnit(
                              cardWidth: (SizeConfig.screenWidth! - 97) / 2,
                              cardHeight:
                                  ((SizeConfig.screenWidth! - 97) / 2) / 1.2,
                              color: GridColor1,
                              cardBodyImgPath: ImageConstants.customer_reg,
                              cardBodyText: 'customer_registration'.tr,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
                                  TrnsType.CashIn.index));

                              // Get.toNamed(
                              //   RouteHelper.getCustomerRegNidCameraRoute(
                              //     AppConstants.REG_IMAGE_TYPE_NID_FRONT,
                              //   ),
                              // );
                            },
                            child: GridCardUnit(
                              cardWidth: (SizeConfig.screenWidth! - 97) / 2,
                              cardHeight:
                                  ((SizeConfig.screenWidth! - 97) / 2) / 1.2,
                              color: GridColor2,
                              cardBodyImgPath: ImageConstants.cashin,
                              cardBodyText: 'cash_in'.tr,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SpaceVerticalMedium(),
                    Padding(
                      padding: EdgeInsets.only(
                          left: HomeLeftPadding, right: HomeRightPadding),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(
                                RouteHelper.getB2bTypesScreen(),
                              );
                            },
                            child: GridCardUnit(
                              cardWidth: (SizeConfig.screenWidth! - 97) / 2,
                              cardHeight:
                                  ((SizeConfig.screenWidth! - 97) / 2) / 1.2,
                              color: GridColor3,
                              cardBodyImgPath: ImageConstants.b2b,
                              cardBodyText: 'b2b'.tr,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(
                                  RouteHelper.getBillpayMainScreeenRoute());
                            },
                            child: GridCardUnit(
                              cardWidth: (SizeConfig.screenWidth! - 97) / 2,
                              cardHeight:
                                  ((SizeConfig.screenWidth! - 97) / 2) / 1.2,
                              color: GridColor4,
                              cardBodyImgPath: ImageConstants.bill_pay,
                              cardBodyText: 'bill_pay'.tr,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SpaceVerticalMedium(),

                    Padding(
                      padding: EdgeInsets.only(
                          left: HomeLeftPadding, right: HomeRightPadding),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(
                                  RouteHelper.getfeesMainScreeenRoute());
                            },
                            child: GridCardUnit(
                              cardWidth: (SizeConfig.screenWidth! - 97) / 2,
                              cardHeight:
                                  ((SizeConfig.screenWidth! - 97) / 2) / 1.2,
                              color: GridColor4,
                              cardBodyImgPath: ImageConstants.bill_pay,
                              cardBodyText: 'fees'.tr,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(RouteHelper.getTrnsInfoInputScreen(
                                  TrnsType.MerchantPayment.index));
                              // showMessageDialog(
                              //     isError: false,
                              //     bodyContent: Column(
                              //       children: [
                              //         Text('not_available'.tr,
                              //             style: RichTextNormaStyle),
                              //         Text('coming_soon'.tr,
                              //             style: RichTextBoldStyle)
                              //       ],
                              //     ),
                              //     footerContent: Text(
                              //       'back'.tr,
                              //       style: TextStyle(
                              //           fontSize: Dimensions.FONT_SIZE_LARGE,
                              //           color: BtnTextColor),
                              //     ),
                              //     footerBgColor: PrimaryColor,
                              //     bodyIcon: "assets/icons/ic_coming_soon.svg",
                              //     footerWidgetOnTap: () {
                              //       Get.back();
                              //     });
                            },
                            child: GridCardUnit(
                              cardWidth: (SizeConfig.screenWidth! - 97) / 2,
                              cardHeight:
                                  ((SizeConfig.screenWidth! - 97) / 2) / 1.2,
                              color: GridColor2,
                              cardBodyImgPath: ImageConstants.merchant_payment,
                              cardBodyText: 'b2b_collection'.tr,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Container(
                    //   height: .2,
                    //   color: SubTextColor,
                    // ),
                    // SizedBox(
                    //   height: 20,
                    // ),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    //   crossAxisAlignment: CrossAxisAlignment.start,
                    //   children: [
                    //     SmallerGridUnit(
                    //       text: 'ফান্ড ট্রান্সফার',
                    //       color: GridColor5,
                    //       path: ImageConstants.fundtransfer,
                    //       onTap: () {
                    //         //todo add click listener
                    //       },
                    //     ),
                    //     SmallerGridUnit(
                    //       text: 'টপ আপ',
                    //       color: GridColor6,
                    //       path: ImageConstants.topup,
                    //       onTap: () {
                    //         //todo add click listener
                    //       },
                    //     ),
                    //     SmallerGridUnit(
                    //       text: 'অ্যাড মানি',
                    //       color: GridColor7,
                    //       path: ImageConstants.add_money,
                    //       onTap: () {
                    //         //todo add click listener
                    //       },
                    //     ),
                    //],
                    //),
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

class SmallerGridUnit extends StatelessWidget {
  final String? text;
  final Color? color;
  final String? path;
  final Function? onTap;

  const SmallerGridUnit({
    Key? key,
    this.color,
    this.path,
    this.text,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Column(
        children: [
          Container(
            height: (SizeConfig.screenWidth! - 100) / 3 - 20,
            width: (SizeConfig.screenWidth! - 100) / 3,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    image: DecorationImage(
                        image: AssetImage(path!), fit: BoxFit.scaleDown),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 10,
          ),
          TitleText(
            text: text,
            fontHeight: 1,
            fontSize: 14,
          ),
        ],
      ),
      onTap: onTap as void Function()?,
    );
  }
}

class GridRow extends StatelessWidget {
  final String? text1;
  final String? text2;
  final Color? color1;
  final Color? color2;
  final String? path1;
  final String? path2;

  final Function? onTap1;
  final Function? onTap2;

  const GridRow({
    Key? key,
    this.color1,
    this.color2,
    this.text1,
    this.text2,
    this.path1,
    this.path2,
    this.onTap1,
    this.onTap2,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          child: Container(
            height: (SizeConfig.screenWidth! - 90) / 2 - 20,
            width: (SizeConfig.screenWidth! - 90) / 2,
            decoration: BoxDecoration(
              color: color1,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    image: DecorationImage(
                        image: AssetImage(path1!), fit: BoxFit.scaleDown),
                  ),
                ),
                SizedBox(
                  height: 15,
                ),
                Center(
                  child: TitleText(
                    text: text1,
                    textAlign: TextAlign.center,
                    fontHeight: 1,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          onTap: onTap1 as void Function()?,
        ),
        GestureDetector(
          child: Container(
            height: (SizeConfig.screenWidth! - 90) / 2 - 20,
            width: (SizeConfig.screenWidth! - 90) / 2,
            decoration: BoxDecoration(
              color: color2,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    image: DecorationImage(
                        image: AssetImage(path2!), fit: BoxFit.scaleDown),
                  ),
                ),
                SizedBox(
                  height: 15,
                ),
                TitleText(
                  text: text2,
                  textAlign: TextAlign.center,
                  fontHeight: 1,
                  fontSize: 14,
                ),
              ],
            ),
          ),
          onTap: onTap2 as void Function()?,
        ),
      ],
    );
  }
}
