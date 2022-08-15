import 'dart:async';

import 'package:agentapp/controller/splash_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:new_version/new_version.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  GlobalKey<ScaffoldState> _globalKey = GlobalKey();
  StreamSubscription<ConnectivityResult> _onConnectivityChanged;
  final newVersion = NewVersion();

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

    _checkAppVersion();
  }

  @override
  void dispose() {
    // _onConnectivityChanged.cancel();
    super.dispose();
  }

  Future<void> _checkAppVersion() async {
    final status = await newVersion.getVersionStatus();
    if (status.localVersion == status.storeVersion) {
      String readyVersion = await getReadyVersion();
      if (readyVersion == status.storeVersion) {
        Get.find<SplashController>().removeSharedData();
        setReadyVersion(status.storeVersion);
      }
      _route();
    } else {
      Get.find<SplashController>().removeSharedData();
      newVersion.showUpdateDialog(
        context: context,
        allowDismissal: false,
        versionStatus: status,
        dialogTitle: 'New Version Available',
        dialogText: 'Please update your app to continue using.',
        updateButtonText: 'Update Now',
      );
    }
  }

  void _route() async {
    Get.find<SplashController>().initSharedData();
    Timer(Duration(seconds: 5), () async {
      if (Get.find<SplashController>().shouldGoToLoginScreen()) {
        //Get.find<SignInController>().updateToken();
        await clearToken();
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
