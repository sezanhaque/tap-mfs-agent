import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:mfs_agent/controller/about_controller.dart';
import 'package:mfs_agent/controller/pin_change_controller.dart';
import 'package:mfs_agent/controller/tap_limit_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/view/base/custom_text_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/bottom_widget.dart';
import 'dart:convert';

import 'package:mfs_agent/view/screens/commonComponents/common_appbar.dart';
import 'package:mfs_agent/view/screens/commonComponents/footer_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/shadowed_dropdown_field.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';
import 'package:path/path.dart';

class TapLimitScreen extends StatefulWidget {
  @override
  _TapLimitScreenState createState() => _TapLimitScreenState();
}

class _TapLimitScreenState extends State<TapLimitScreen> {
  var list = ['Daily', 'Monthly'];
  var selectedItem = '';

  @override
  void initState() {
    selectedItem = list[0];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(text: "text_side_menu_tap_limit".tr),
      body: SafeArea(
        child: GetBuilder<TapLimitController>(builder: (tapController) {
          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppLeftPadding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: TitleText(
                          text: "top_up_limit_dashboard".tr,
                        ),
                      ),
                      DropdownButton<String>(
                        isDense: false,
                        hint: Text('Daily'),
                        value: selectedItem,
                        icon: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(),
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            size: 22,
                          ),
                          onPressed: null,
                          disabledColor: PrimaryColor,
                        ),
                        elevation: 1,
                        underline: SizedBox(),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                          fontWeight: FontWeight.normal,
                        ),
                        selectedItemBuilder: (BuildContext context) {
                          return list.map<Widget>((String item) {
                            return Container(
                                alignment: Alignment.centerLeft,
                                width: 80,
                                child: Text(item, textAlign: TextAlign.end));
                          }).toList();
                        },
                        items: list.map((String item) {
                          return DropdownMenuItem<String>(
                            child: Text(item),
                            value: item,
                          );
                        }).toList(),
                        onChanged: (String newValue) {
                          setState(() {
                            selectedItem = newValue;
                          });
                        },
                      ),
                    ],
                  ),
                  Divider(
                    thickness: 1,
                  ),
                  SpaceVerticalSmall(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LimitUnit(
                        titleColor: ErrorColor,
                      ),
                      LimitUnit(
                        titleColor: ErrorColor,
                      ),
                    ],
                  ),
                  SpaceVerticalLarge(),
                  TitleText(
                    text: "cash_in_limit_dashboard".tr,
                  ),
                  Divider(
                    thickness: 1,
                  ),
                  SpaceVerticalSmall(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LimitUnit(
                        titleColor: kPrimaryColor,
                      ),
                      LimitUnit(
                        titleColor: kPrimaryColor,
                      ),
                    ],
                  ),
                  SpaceVerticalLarge(),
                  TitleText(
                    text: "cash_out_limit_dashboard".tr,
                  ),
                  Divider(
                    thickness: 1,
                  ),
                  SpaceVerticalSmall(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LimitUnit(
                        titleColor: ErrorColor,
                      ),
                      LimitUnit(
                        titleColor: ErrorColor,
                      ),
                    ],
                  ),
                  SpaceVerticalLarge(),
                  TitleText(
                    text: "cash_in_limit_dashboard".tr,
                  ),
                  Divider(
                    thickness: 1,
                  ),
                  SpaceVerticalSmall(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LimitUnit(
                        titleColor: ErrorColor,
                      ),
                      LimitUnit(
                        titleColor: ErrorColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class LimitUnit extends StatelessWidget {
  Color titleColor;

  LimitUnit({
    this.titleColor,
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: (SizeConfig.screenWidth - 70) / 2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TitleText(
            text: "Total Top Up",
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: titleColor,
          ),
          SizedBox(
            height: 10,
          ),
          TitleText(
            text: "50/500",
            fontSize: 16,
          ),
          SizedBox(
            height: 10,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TitleText(
                text: "450টি বাকি ",
                fontSize: 10,
              ),
              SizedBox(
                width: 5,
              ),
              TitleText(
                text: "রবিবার,  3:12pm",
                fontSize: 10,
              )
            ],
          )
        ],
      ),
    );
  }
}
