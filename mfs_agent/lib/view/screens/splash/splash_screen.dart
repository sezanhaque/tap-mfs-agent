import 'package:agentapp/controller/sim_state_controller.dart';
import 'package:agentapp/controller/splash_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _globalKey = GlobalKey();

  late AnimationController _controller;

  /// Force update / maintenance check, started now so it runs while the logo
  /// animates. Resolves true when the app is blocked.
  late final Future<bool> _appUpdateGate;

  @override
  void initState() {
    super.initState();
    Get.find<SplashController>().initSharedData();
    _appUpdateGate = Get.find<SplashController>().checkAppUpdateGate();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Navigate to the appropriate screen based on the user's login status
  void _route() async {
    // Blocked: stay on splash under the GateHost overlay.
    if (await _appUpdateGate) return;

    Future.delayed(Duration(seconds: 3)).then((value) async {
      Get.put(SimStateController());
    });

    if (Get.find<SplashController>().shouldGoToLoginScreen()) {
      await clearToken();
      var mobileNumber = Get.find<SplashController>().getUserMobileNumber();
      Get.offAllNamed(RouteHelper.getSignInRoute(mobileNumber));
    } else {
      Get.find<SplashController>().clearRegDone();
      Get.offAllNamed(RouteHelper.getUserMobileNumberInputRoute());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _globalKey,
      body: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.95,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(Dimensions.PADDING_SIZE_LARGE),
                child: Lottie.asset(
                  ImageConstants.logo_tap_lottie,
                  fit: BoxFit.scaleDown,
                  width: 200,
                  height: 250,
                  alignment: Alignment(0, 0),
                  animate: true,
                  repeat: false,
                  controller: _controller,
                  onLoaded: (composition) {
                    // Set the duration to the Lottie's duration and play the animation
                    _controller.duration = composition.duration;
                    _controller.forward();

                    // Navigate only after the animation is done playing
                    _controller.addStatusListener((AnimationStatus status) {
                      if (status == AnimationStatus.completed) {
                        _route();
                      }
                    });
                  },
                ),
              ),
            ),
          ),
          Text(
            "version".tr,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
