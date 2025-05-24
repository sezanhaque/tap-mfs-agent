import 'package:agentapp/controller/statement_controller.dart';
import 'package:agentapp/view/screens/home/home_screen.dart';
import 'package:agentapp/view/screens/home/statement_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class DashboardScreen extends StatefulWidget {
  final int pageIndex;
  DashboardScreen({required this.pageIndex});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  PageController? _pageController;
  int _pageIndex = 0;
  late List<Widget> _screens;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  @override
  void initState() {
    super.initState();

    _pageIndex = widget.pageIndex;

    _pageController = PageController(initialPage: widget.pageIndex);

    _screens = [
      HomeScreen(),
      StatementPage(),
    ];

    var androidInitialize = AndroidInitializationSettings('notification_icon');
    var iOSInitialize = DarwinInitializationSettings();
    var initializationSettings = InitializationSettings(
      android: androidInitialize,
      iOS: iOSInitialize,
    );
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) => () async {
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
                ],
              ),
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
    // Reset the statement page when debug mode is on
    // this is for manual receipt download in debug mode
    if (kDebugMode && pageIndex == 1) {
      Get.find<StatementController>().resetThisPage();
    }
    
    setState(() {
      _pageController!.jumpToPage(pageIndex);
      _pageIndex = pageIndex;
    });
  }
}
