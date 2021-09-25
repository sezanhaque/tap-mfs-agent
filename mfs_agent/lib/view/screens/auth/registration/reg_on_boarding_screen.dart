import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/localization_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/custom_raised_button.dart';

class RegOnBoardingScreen extends StatefulWidget {
  const RegOnBoardingScreen({Key key}) : super(key: key);

  @override
  _RegOnBoardingScreenState createState() => _RegOnBoardingScreenState();
}

class _RegOnBoardingScreenState extends State<RegOnBoardingScreen> {
  @override
  Widget build(BuildContext context) {
    Size windowSize = MediaQuery.of(context).size;
    double containerWidth = windowSize.width;
    double containerHeight = windowSize.height;

    List<List<String>> list = [[], [], []];

    int _current = 0;

    Container buildDot({int index}) {
      return Container(
        margin: EdgeInsets.only(right: 5),
        height: 8,
        width: _current == index ? 25 : 10,
        decoration: BoxDecoration(
            color: _current == index
                ? Color(0xff00b446)
                : Color(0xff00b446).withOpacity(.5),
            borderRadius: BorderRadius.circular(3)),
      );
    }

    List<Widget> sliders(List<List<String>> list) {
      return list
          .map((item) => Container(
                child: Container(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Column(
                      children: [
                        Container(
                          height: 200, //getProportionateScreenHeight(40),
                          width: 220, //getProportionateScreenHeight(40),
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image:
                                  AssetImage(ImageConstants.icon_on_boarding),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        // TitleText(
                        //   text: item[0],
                        //   textAlign: TextAlign.center,
                        //   fontSize: 20,
                        //   fontWeight: FontWeight.bold,
                        // ),
                        // TitleText(
                        //   text: item[1],
                        //   //'Fit your ID within the margins, and make sure\n you’re nor covering any information',
                        //   textAlign: TextAlign.center,
                        //   fontSize: 16,
                        // )
                      ],
                    ),
                  ),
                ),
              ))
          .toList();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        child: Stack(
          children: [
            Container(
              height: containerHeight,
              width: containerWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    //child: upperPart(context),
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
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
                                      //aspectRatio: 2.5,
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                  Expanded(
                    child: bottomPart(context),
                    flex: 1,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 80,
              right: 30,
              child: CustomRaisedButton(
                text: 'language_toggle'.tr,
                onTap: () {
                  Get.find<LocalizationController>().toggleLanguage();
                },
              ),
              // child: Container(
              //   padding: EdgeInsets.all(10),
              //   decoration: BoxDecoration(
              //     color: Colors.white,
              //     border: Border.all(
              //       color: COLOR_ACCENT,
              //       width: 1,
              //     ),
              //     borderRadius: BorderRadius.all(Radius.circular(10)),
              //   ),
              //   child: Text(
              //     "language",
              //     style: TextStyle(
              //       fontSize: 12,
              //       color: COLOR_ACCENT,
              //       fontWeight: FontWeight.bold,
              //     ),
              //   ).tr(),
              // ),
            ),
          ],
        ),
      ),
    );
  }

  Container bottomPart(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Color(0xff00b446),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 30,
          ),
          Text(
            "text_send_money_easily".tr,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(
            height: 10,
          ),
          Text(
            "text_pay_our_merchants".tr,
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
            ),
          ),
          SizedBox(
            height: 30,
          ),
          Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 30),
              width: double.infinity,
              child: RaisedButton(
                elevation: 5,
                // onPressed: () => print('Login button pressed'),
                // onPressed: callback,
                onPressed: () {
                  // SessionManager.setFirstTime(SessionManagerKeys.IS_FIRST_TIME, false);
                  // Navigator.pushReplacement(
                  //   context,
                  //   MaterialPageRoute(builder: (context) {
                  //     return CheckUserPage();
                  //   }),
                  // );
                },
                padding: EdgeInsets.all(15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                color: Colors.white,
                child: InkWell(
                  onTap: () {
                    Get.toNamed(RouteHelper.getUserStatusRoute());
                  },
                  child: Ink(
                    child: Text(
                      "text_start".tr,
                      style: TextStyle(
                        color: Color(0xff00b446),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
