import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  String text;
  Function action;
  bool showTitle;
  bool showAction;
  bool showLeading;

  CommonAppBar({
    Key key,
    this.text,
    this.action = null,
    this.showTitle = true,
    this.showAction = true,
    this.showLeading = true,
  })  : preferredSize = Size.fromHeight(55.0),
        super(key: key);

  @override
  final Size preferredSize;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: showTitle ? 1 : 0,
      centerTitle: false,
      leadingWidth: 25,
      leading: showLeading
          ? IconButton(
              icon: Icon(
                Icons.arrow_back,
                size: 24,
                color: PrimaryColor,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            )
          : null,
      title: TitleText(
        text: showTitle ? text : '',
        fontSize: 18,
        color: SubTextColor,
      ),
      actions: [
        if (showAction)
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: IconButton(
              iconSize: 24,
              padding: EdgeInsets.zero,
              alignment: Alignment.centerRight,
              icon: Icon(Icons.home),
              color: PrimaryColor,
              onPressed: action,
            ),
          ),
      ],
    );
  }
}
