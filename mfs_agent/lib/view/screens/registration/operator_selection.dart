import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/models/static_data.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:get/get.dart';

class OperatorSelection extends StatefulWidget {
  OperatorSelection({Key key}) : super(key: key);

  @override
  _OperatorSelectionState createState() => _OperatorSelectionState();
}

class _OperatorSelectionState extends State<OperatorSelection> {
  Color borderColor = RadiusColor;
  String isSelected = '0';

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
                title: 'পরবর্তী ধাপ',
                onPress: () {
                  //Navigator.pushNamed(context, '/otp-input');
                  Get.toNamed(RouteHelper.getotpInputRoute());
                },
              ),
            ),
          ],
        ),
        body: Container(
          child: Padding(
            padding: EdgeInsets.only(
              left: AppLeftPadding,
              right: AppRightPadding,
              top: 20,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomIconButton(
                  icon: Icons.arrow_back,
                ),
                SizedBox(
                  height: 20,
                ),
                Text(
                  'মোবাইল অপারেটর সিলেক্ট করুন',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300),
                ),
                SizedBox(
                  height: 20,
                ),
                Wrap(
                    spacing: 30.0,
                    runSpacing: 20.0,
                    alignment: WrapAlignment.start,
                    direction: Axis.horizontal,
                    children: [
                      for (var item in operators)
                        InkWell(
                          child: Container(
                            height: (SizeConfig.screenWidth -
                                    (AppLeftPadding + AppRightPadding + 60)) /
                                3,
                            width: (SizeConfig.screenWidth -
                                    (AppLeftPadding + AppRightPadding + 60)) /
                                3,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: isSelected == item.key
                                      ? PrimaryColor
                                      : borderColor, //Colors.black,
                                  blurRadius: 5,
                                  spreadRadius: .2,
                                ),
                              ],
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10)),
                              image: DecorationImage(
                                  image: AssetImage(item.value),
                                  fit: BoxFit.scaleDown),
                            ),
                          ),
                          onTap: () {
                            setState(() {
                              isSelected = item.key;
                            });
                          },
                        ),
                    ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
