import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_navbar.dart';
import 'package:mfs_agent/view/screens/commonComponents/svg_icon.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';
import 'package:mfs_agent/util/images.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 3,
          toolbarHeight: 60,
          leading: Padding(
            padding: EdgeInsets.only(left: 20),
            child: Container(
              height: getProportionateScreenHeight(70),
              width: getProportionateScreenHeight(60),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(10)),
                image: DecorationImage(
                  image: AssetImage(Images.logo),
                  fit: BoxFit.scaleDown,
                ),
              ),
            ),
          ),
          actions: <Widget>[
            IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.notifications_none,
                color: PrimaryColor,
              ),
              onPressed: () {},
            ),
            IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.format_align_right,
                color: Color(0xFFB4B3B3),
              ),
              onPressed: () {},
            ),
          ],
        ),
        bottomNavigationBar: BottomNavBar(),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
                left: AppLeftPadding, right: AppRightPadding, top: 30),
            child: Row(
              children: [
                Container(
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
                SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TitleText(
                        text: 'মায়ের দোয়া টেলিকম',
                        fontSize: 22,
                        fontHeight: 1,
                      ),
                      TitleText(
                        text: 'ব্যালেন্স চেক করতে এখানে ট্যাপ করুন',
                        fontSize: 14,
                        fontHeight: 1,
                        color: SubTextColor,
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    //color: Colors.white,
                    //borderRadius: BorderRadius.all(Radius.circular(10)),
                    image: DecorationImage(
                        image: AssetImage(Images.click), fit: BoxFit.scaleDown),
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
