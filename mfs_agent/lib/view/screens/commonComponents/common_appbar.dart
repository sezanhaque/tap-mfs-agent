import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  String text;

  CommonAppBar({
    Key key,
    this.text,
  })  : preferredSize = Size.fromHeight(55.0),
        super(key: key);

  @override
  final Size preferredSize;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      centerTitle: false,
      leadingWidth: 25,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          size: 24,
          color: PrimaryColor,
        ),
        onPressed: () {},
      ),
      title: TitleText(
        text: text,
        fontSize: 18,
        color: SubTextColor,
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: CustomIconButton(
            icon: Icons.home,
            color: PrimaryColor,
            alignment: Alignment.centerRight,
          ),
        ),
      ],
    );
  }
}
