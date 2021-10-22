import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';
import 'package:mfs_agent/view/screens/home/tab_features.dart';
import 'package:get/get.dart';

// class StatementPage extends StatelessWidget {
//   const StatementPage({Key key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(
//         text: 'statement'.tr,
//         showAction: false,
//         showLeading: false,
//       ),
//       body: StatementTabBarFeatures(),
//     );
//   }
// }

class StatementPage extends StatelessWidget {
  const StatementPage({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        //bottomNavigationBar: BottomNavBar(),
        body: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(
                    left: AppLeftPadding,
                    right: AppRightPadding,
                    top: 30,
                    bottom: 20),
                child: Row(
                  children: [
                    TitleText(
                      text: 'statement'.tr,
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
              Column(
                children: List.generate(10, (index) {
                  return Column(
                    children: [
                      StatementUnit(),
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
    );
  }
}

class StatementUnit extends StatelessWidget {
  const StatementUnit({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: EdgeInsets.only(left: 20, right: 20),
        child: Column(
          children: [
            SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: getProportionateScreenHeight(40),
                  width: getProportionateScreenWidth(40),
                  decoration: BoxDecoration(
                    color: BtnDisableColor,
                    //shape: BoxShape.circle,
                    borderRadius: BorderRadius.circular(50),
                    image: DecorationImage(
                        image: AssetImage(ImageConstants.offer),
                        fit: BoxFit.scaleDown),
                  ),
                ),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TitleText(
                        text: 'new_agent_acquisition'.tr,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        //fontHeight: 1,
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      TitleText(
                        text: 'April 03 - April 30',
                        fontSize: 16,
                        fontHeight: 1,
                        color: Color(0xFF3C3C3C),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      TitleText(
                        text: 'April 03 - April 30',
                        fontSize: 16,
                        fontHeight: 1,
                        color: Color(0xFF3C3C3C),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 10,
                ),
                Column(
                  children: [
                    TitleText(
                      text: 'new_agent',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      //fontHeight: 1,
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    TitleText(
                      text: 'April 30',
                      fontSize: 16,
                      fontHeight: 1,
                      color: Color(0xFF3C3C3C),
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
