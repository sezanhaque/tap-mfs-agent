import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class RegNidInstructionsScreen extends StatefulWidget {
  RegNidInstructionsScreen({Key key}) : super(key: key);

  @override
  _RegNidInstructionsScreenState createState() =>
      _RegNidInstructionsScreenState();
}

class _RegNidInstructionsScreenState extends State<RegNidInstructionsScreen> {
  List<List<String>> list = [
    [
      'assets/image/nid_card.png',
      'For best result, have your ID\n on Flat Surface',
      'Fit your ID within the margins, and make sure\n you’re not covering any information',
    ],
    [
      'assets/image/nid_card2.png',
      'Make sure there is no glare or\n holograms',
      'Both can be caused by strong frontal and\n overhead light'
    ],
    [
      'assets/image/nid_card3.png',
      'Have your ID steady\n and in focus',
      'Make sure that when capturing your ID, it’s\n not out of focus'
    ]
  ];

  int _current = 0;

  Container buildDot({int index}) {
    return Container(
      margin: EdgeInsets.only(right: 5),
      height: 4,
      width: _current == index ? 15 : 6,
      decoration: BoxDecoration(
          color: _current == index ? Colors.black : Colors.grey[400],
          borderRadius: BorderRadius.circular(3)),
    );
  }

  List<Widget> sliders(List<List<String>> list) {
    return list
        .map((item) => Container(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Column(
                  children: [
                    Container(
                      height: getProportionateScreenHeight(250),
                      //width: getProportionateScreenHeight(350),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        image: DecorationImage(
                            image: AssetImage(item[0]), fit: BoxFit.scaleDown),
                      ),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    TitleText(
                      text: item[1],
                      textAlign: TextAlign.center,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    TitleText(
                      text: item[2],
                      //'Fit your ID within the margins, and make sure\n you’re nor covering any information',
                      textAlign: TextAlign.center,
                      fontSize: 16,
                    )
                  ],
                ),
              ),
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: BottomWidget(
          children: [
            Padding(
              padding: EdgeInsets.only(
                  bottom: SizeConfig.screenHeight * FooterTextPadding),
              child: FooterButton(
                title: 'capture_photo'.tr,
                onPress: () {
                  Get.toNamed(RouteHelper.getRegNidCameraRoute(
                      AppConstants.REG_IMAGE_TYPE_NID_FRONT));
                },
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Container(
            child: Padding(
              padding: EdgeInsets.only(
                left: AppLeftPadding,
                right: AppRightPadding,
                top: 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CustomIconButton(
                        icon: Icons.arrow_back,
                        onPressed: () {
                          Get.back();
                        },
                      ),
                      TitleText(
                        text: 'Step 1/5',
                      )
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  TitleText(
                    text: 'capture_your_nid_card'.tr,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  // Container(
                  //   height: getProportionateScreenHeight(250),
                  //   //width: getProportionateScreenHeight(350),
                  //   decoration: BoxDecoration(
                  //     color: Colors.white,
                  //     borderRadius: BorderRadius.all(Radius.circular(10)),
                  //     image: DecorationImage(
                  //         image: AssetImage('assets/image/nid_card.png'),
                  //         fit: BoxFit.scaleDown),
                  //   ),
                  // ),
                  // SizedBox(
                  //   height: 20,
                  // ),
                  Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5.0),
                        child: CarouselSlider(
                          items: sliders(list),
                          options: CarouselOptions(
                              viewportFraction: 1.0,
                              autoPlay: true,
                              enlargeCenterPage: true,
                              aspectRatio: .8, //2.5,
                              onPageChanged: (index, reason) {
                                setState(() {
                                  _current = index;
                                });
                              }),
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Column(
                        children: [
                          Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(list.length,
                                  (index) => buildDot(index: index))),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
