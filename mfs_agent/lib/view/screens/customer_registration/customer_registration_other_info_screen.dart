import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_text_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class CustomerRegistartionOtherInfoScreen extends StatelessWidget {
  const CustomerRegistartionOtherInfoScreen({Key key}) : super(key: key);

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
              child: Column(
                children: [
                  FooterButton(
                    title: 'পরবর্তী ধাপ',
                    onPress: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Container(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: AppLeftPadding,
                    right: AppRightPadding,
                    top: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CustomIconButton(
                            icon: Icons.arrow_back,
                            color: PrimaryColor,
                          ),
                          TitleText(
                            text: 'কাস্টমার রেজিস্ট্রেশন',
                            fontSize: 20,
                            color: SubTextColor,
                          ),
                        ],
                      ),
                      CustomIconButton(
                        icon: Icons.home,
                        color: PrimaryColor,
                        alignment: Alignment.centerRight,
                      ),
                    ],
                  ),
                ),
                Container(
                  height: .2,
                  color: SubTextColor,
                ),
                SizedBox(
                  height: 20,
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: AppLeftPadding,
                    right: AppRightPadding,
                  ),
                  child: Column(
                    children: [
                      Text(
                        'অন্যান্য ইনফরমেশন',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w300,
                          //color: SubTextColor,
                        ),
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedTextField(
                        hintText: 'নাম',
                        keyboardType: TextInputType.name,
                        onChange: (value) {},
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedDropDownField(
                        hintText: 'লিঙ্গ',
                        keyboardType: TextInputType.name,
                        onChange: (value) {},
                      ),
                      SizedBox(
                        height: 15,
                      ),
                      ShadowedTextField(
                        hintText: 'পেশা',
                        keyboardType: TextInputType.name,
                        onChange: (value) {},
                      ),
                      SizedBox(
                        height: 15,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
