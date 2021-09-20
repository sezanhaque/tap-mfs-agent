import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';

class Notifications extends StatelessWidget {
  const Notifications({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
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
                    children: [
                      CustomIconButton(
                        icon: Icons.arrow_back,
                        color: PrimaryColor,
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      TitleText(
                        text: 'notification'.tr,
                        fontSize: 20,
                        color: SubTextColor,
                      ),
                    ],
                  ),
                ),
                Container(
                  height: .2,
                  color: SubTextColor,
                ),
                SizedBox(
                  height: 30,
                ),
                Column(
                  children: List.generate(10, (index) {
                    return Column(
                      children: [
                        NotificationUnit(),
                        SizedBox(
                          height: 20,
                        )
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NotificationUnit extends StatelessWidget {
  const NotificationUnit({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: AppLeftPadding,
            right: AppRightPadding,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: getProportionateScreenWidth(50),
                width: getProportionateScreenWidth(50),
                decoration: BoxDecoration(
                  color: BtnDisableColor,
                  shape: BoxShape.circle,
                  image: DecorationImage(
                      image: AssetImage(ImageConstants.customer_reg),
                      fit: BoxFit.scaleDown),
                ),
              ),
              SizedBox(
                width: 30,
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitleText(
                      text: 'new_customer_reg'.tr,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      //fontHeight: 1,
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    TitleText(
                      text:
                          'Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod….',
                      fontSize: 16,
                      fontHeight: 1,
                      color: Color(0xFF3C3C3C),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Row(
                      children: [
                        TitleText(
                          text: 'May 30',
                          fontSize: 12,
                          fontHeight: 1,
                          color: SubTextColor,
                        ),
                        SizedBox(
                          width: 5,
                        ),
                        Icon(
                          Icons.circle,
                          color: SubTextColor,
                          size: 6,
                        ),
                        SizedBox(
                          width: 5,
                        ),
                        TitleText(
                          text: '3:12 pm',
                          fontSize: 12,
                          fontHeight: 1,
                          color: SubTextColor,
                        ),
                        SizedBox(
                          width: 5,
                        ),
                        Icon(
                          Icons.circle,
                          color: SubTextColor,
                          size: 6,
                        ),
                        SizedBox(
                          width: 5,
                        ),
                        TitleText(
                          text: 'by System',
                          fontSize: 12,
                          fontHeight: 1,
                          color: SubTextColor,
                        ),
                      ],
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
        Container(
          height: .2,
          color: SubTextColor,
        ),
      ],
    );
  }
}
