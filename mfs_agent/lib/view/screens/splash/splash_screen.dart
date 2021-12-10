import 'dart:async';

import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/splash_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  GlobalKey<ScaffoldState> _globalKey = GlobalKey();
  StreamSubscription<ConnectivityResult> _onConnectivityChanged;

  @override
  void initState() {
    super.initState();

    // bool _firstTime = true;
    // _onConnectivityChanged = Connectivity()
    //     .onConnectivityChanged
    //     .listen((ConnectivityResult result) {
    //   if (!_firstTime) {
    //     bool isNotConnected = result != ConnectivityResult.wifi &&
    //         result != ConnectivityResult.mobile;
    //     isNotConnected
    //         ? SizedBox()
    //         : ScaffoldMessenger.of(context).hideCurrentSnackBar();
    //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    //       backgroundColor: isNotConnected ? Colors.red : Colors.green,
    //       duration: Duration(seconds: isNotConnected ? 6000 : 3),
    //       content: Text(
    //         isNotConnected ? 'no_connection' : 'connected',
    //         textAlign: TextAlign.center,
    //       ),
    //     ));
    //     if (!isNotConnected) {
    //       _route();
    //     }
    //   }
    //   _firstTime = false;
    // });

    Get.find<SplashController>().initSharedData();
    _route();
  }

  @override
  void dispose() {
    // _onConnectivityChanged.cancel();
    super.dispose();
  }

  void _route() {
    /*Get.find<SplashController>().getConfigData().then((isSuccess) {
      if (isSuccess) {*/
    Timer(Duration(seconds: 5), () async {
      if (Get.find<SplashController>().shouldGoToLoginScreen()) {
        //Get.find<SignInController>().updateToken();
        var mobileNumber = Get.find<SplashController>().getUserMobileNumber();
        Get.offAllNamed(RouteHelper.getSignInRoute(mobileNumber));
      } else {
        Get.find<SplashController>().clearRegDone();
        // Get.offAllNamed(RouteHelper.getOnBoardingRoute());
        Get.offAllNamed(RouteHelper.getUserMobileNumberInputRoute());
        /*if (AppConstants.languages.length > 1 &&
                Get.find<SplashController>().showIntro()) {
              Get.offNamed(RouteHelper.getSignInRoute());
              //Get.offNamed(RouteHelper.getLanguageRoute('splash'));
            } else {
              //when user is new
              Get.offNamed(RouteHelper.getSignInRoute());
            }*/
      }
    });
    /*}
    });*/
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _globalKey,
      body: Container(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(Dimensions.PADDING_SIZE_LARGE),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Image.asset(
                ImageConstants.logo_tap_gif,
                height: 130,
                fit: BoxFit.fitHeight,
              ),
              /*Lottie.asset(
                'assets/lottie/tap_lottie.json',
                fit: BoxFit.scaleDown,
                width: 200,
                height: 250,
                */ /*alignment: Alignment(0, 0),*/ /*
                animate: true,
                repeat: true,
              ),*/
              // SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_SMALL),
              // Container(
              //   width: 100,
              //   padding: const EdgeInsets.all(2.0),
              //   decoration: BoxDecoration(
              //     border: Border.all(width: .7),
              //     color: Colors.transparent,
              //     borderRadius: BorderRadius.all(Radius.circular(10)),
              //   ),
              //   child: ClipRRect(
              //     borderRadius: BorderRadius.all(Radius.circular(10)),
              //     child: LinearProgressIndicator(
              //       backgroundColor: Colors.white,
              //       valueColor:
              //           new AlwaysStoppedAnimation<Color>(Colors.lightBlueAccent),
              //     ),
              //   ),
              // ),
              /*Text(AppConstants.APP_NAME,
                  style: robotoMedium.copyWith(fontSize: 25),
                  textAlign: TextAlign.center),
              SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
              Text('suffix_name'.tr,
                  style: robotoRegular.copyWith(
                      fontSize: Dimensions.FONT_SIZE_LARGE),
                  textAlign: TextAlign.center),*/
            ]),
          ),
        ),
      ),
    );
  }
}
