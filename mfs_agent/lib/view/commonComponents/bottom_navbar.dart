import 'package:flutter/material.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/svg_icon.dart';

class BottomNavBar extends StatelessWidget {
  final int currentTab;
  const BottomNavBar({
    Key key,
    this.currentTab = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
        notchMargin: 5.0,
        elevation: 12,
        shape: CircularNotchedRectangle(),
        child: Container(
          transform: Matrix4.translationValues(-22, 0, 0),
          margin: EdgeInsets.only(right: 60),
          height: 55,
          width: SizeConfig.screenWidth,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              IconButton(
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                  icon: SvgIcon(
                    iconpath: ImageConstants.home_outlined,
                    color: currentTab == 0 ? Colors.black : Colors.grey,
                    height: 25,
                  ),
                  onPressed: () {
                    //Navigator.pushNamed(context, '/home');
                  }),
              IconButton(
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                  icon: SvgIcon(
                    iconpath: ImageConstants.home_outlined,
                    color: currentTab == 1 ? Colors.black : Colors.grey,
                    height: 25,
                  ),
                  onPressed: () {
                    //Navigator.pushNamed(context, '/favourites');
                  }),
              IconButton(
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                  icon: SvgIcon(
                    iconpath: ImageConstants.home_outlined,
                    color: currentTab == 2 ? Colors.black : Colors.grey,
                    height: 25,
                  ),
                  onPressed: () {
                    //Navigator.pushNamed(context, '/profile');
                  }),
            ],
          ),
        ));
  }
}
