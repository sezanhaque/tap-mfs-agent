import 'package:flutter_svg/svg.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/view/screens/dashboard/widget/bottom_nav_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/view/screens/home/Offer.dart';
import 'package:mfs_agent/view/screens/home/home_screen.dart';
import 'package:mfs_agent/view/screens/home/statement.dart';

class DashboardScreen extends StatefulWidget {
  final int pageIndex;
  DashboardScreen({@required this.pageIndex});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  PageController _pageController;
  int _pageIndex = 0;
  List<Widget> _screens;
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  @override
  void initState() {
    super.initState();

    _pageIndex = widget.pageIndex;

    _pageController = PageController(initialPage: widget.pageIndex);

    _screens = [
      //HomeScreen(navigateTo: (int pageIndex) => _setPage(pageIndex)),
      HomeScreen(),
      StatementPage(),
      Offer(),
      // OrderRequestScreen(),
      // OrderScreen(),
      // ProfileScreen(),
      // Container(),
      //Container(),
      //Container(),
      //Container(),
    ];

    var androidInitialize = AndroidInitializationSettings('notification_icon');
    var iOSInitialize = IOSInitializationSettings();
    var initializationsSettings =
        InitializationSettings(android: androidInitialize, iOS: iOSInitialize);
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    flutterLocalNotificationsPlugin.initialize(initializationsSettings);

    /*FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("onMessage: ${message.data}");
      NotificationHelper.showNotification(message.data, flutterLocalNotificationsPlugin);
      Get.find<OrderController>().getLatestOrders();
      Get.find<OrderController>().getAllOrders();
      Get.find<OrderController>().getCurrentOrders();
    });*/
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_pageIndex != 0) {
          _setPage(0);
          return false;
        } else {
          return true;
        }
      },
      child: Scaffold(
        bottomNavigationBar: GetPlatform.isDesktop
            ? SizedBox()
            : BottomNavigationBar(
                selectedItemColor: Colors.green.shade500,
                currentIndex: _pageIndex,
                onTap: _setPage,
                items: <BottomNavigationBarItem>[
                  BottomNavigationBarItem(
                      icon: SvgPicture.asset("assets/icons/ic_home_u.svg"),
                      label: "home".tr,
                      backgroundColor: Colors.green.shade500,
                      activeIcon: SvgPicture.asset("assets/icons/ic_home.svg")),
                  BottomNavigationBarItem(
                      icon: SvgPicture.asset("assets/icons/ic_statement.svg"),
                      label: "statement".tr,
                      backgroundColor: Colors.green.shade500,
                      activeIcon: SvgPicture.asset(
                          "assets/icons/ic_statement_selected.svg")),
                  BottomNavigationBarItem(
                      icon: SvgPicture.asset("assets/icons/ic_offer.svg"),
                      label: "offer".tr,
                      backgroundColor: Colors.green.shade500,
                      activeIcon: SvgPicture.asset(
                          "assets/icons/ic_offer_selected.svg"))
                ],
              ),
        // BottomAppBar(
        //     elevation: 5,
        //     notchMargin: 5,
        //     shape: CircularNotchedRectangle(),
        //     child: Padding(
        //       padding: EdgeInsets.all(Dimensions.PADDING_SIZE_EXTRA_SMALL),
        //       child: Row(
        //         children: [
        //           BottomNavItem(
        //               iconData: Icons.home,
        //               isSelected: _pageIndex == 0,
        //               onTap: () => _setPage(0)),
        //           BottomNavItem(
        //               iconData: Icons.list_alt_rounded,
        //               isSelected: _pageIndex == 1,
        //               onTap: () => _setPage(1)),
        //           BottomNavItem(
        //               iconData: Icons.shopping_bag,
        //               isSelected: _pageIndex == 2,
        //               onTap: () => _setPage(2)),
        //           BottomNavItem(
        //               iconData: Icons.person,
        //               isSelected: _pageIndex == 3,
        //               onTap: () => _setPage(3)),
        //         ],
        //       ),
        //     ),
        //   ),
        body: PageView.builder(
          controller: _pageController,
          itemCount: _screens.length,
          physics: NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return _screens[index];
          },
        ),
      ),
    );
  }

  void _setPage(int pageIndex) {
    setState(() {
      _pageController.jumpToPage(pageIndex);
      _pageIndex = pageIndex;
    });
  }
}
