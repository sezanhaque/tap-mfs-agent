import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'package:mfs_agent/view/screens/commonComponents/common_appbar.dart';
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
        appBar: CommonAppBar(
          text: 'কাস্টমার রেজিস্ট্রেশন',
        ),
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
                          fontSize: 18,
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
