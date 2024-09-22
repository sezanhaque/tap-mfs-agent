import 'dart:async';
import 'dart:io';

import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InternetController extends GetxController {
  final Connectivity connectivity;
  final SharedPreferences sharedPreferences;

  Timer? _timer;
  bool isOnline = false;
  bool _firstTime = true;
  bool _rechekingInternet = false;

  /// If already one Error Dialog is showing, then don't show another one
  bool isErrorDialogShown = false;

  static const int DEFAULT_PORT = 53;
  static const Duration DEFAULT_TIMEOUT = const Duration(seconds: 5);
  static InternetAddress DEFAULT_HOST = InternetAddress('8.8.8.8');

  //This is how we'll allow subscribing to connection changes
  // StreamController _controller = new StreamController.broadcast();

  InternetController(
      {required this.connectivity, required this.sharedPreferences});

  Future<void> initialize() async {
    /// If this is the first time, then check for an internet connection after 10 seconds to load the app
    /// If it's not, then immediately check the connection status
    if (_firstTime) {
      await Future.delayed(Duration(seconds: 10), () async {
        await connectivity.checkConnectivity().then((result) {
          _checkConnectionStatus(result: result);
        }).then((_) {
          _firstTime = false;
        });
      });
    } else {
      await connectivity.checkConnectivity().then((result) {
        _checkConnectionStatus(result: result);
      }).then((_) {
        _firstTime = false;
      });
    }

    /// Listen to connection changes
    connectivity.onConnectivityChanged.listen((result) {
      _checkConnectionStatus(result: result);
    });
  }

  /// This is the method that will be called to check the connection status
  Future<void> _checkConnectionStatus(
      {required ConnectivityResult result}) async {
    /// If the result is wifi/mobile, then check the connection status
    if (result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile) {
      // print("Result: $result");
      await checkInternetConnection().then((result) async {
        /// If internet connection is not available
        /// then goto the recheckInternet method to check the connection continuously
        if (!result) {
          await recheckInternet();
        }
      });
    }

    /// If the recheckInternet is already in progress, then don't do anything
    else if (!_rechekingInternet) {
      isOnline = false;
      isErrorDialogShown == false ? getErrorDialog() : null;
      await recheckInternet();
    }

    /// If internet is not available, then show error dialog
    isOnline ? isErrorDialogShown = false : null;
  }

  /// This is the method that will be called to check the internet connection
  Future<bool> checkInternetConnection() async {
    // print("is online: $isOnline");

    Socket? socketRequest;
    try {
      socketRequest = await Socket.connect(
        DEFAULT_HOST,
        DEFAULT_PORT,
        timeout: DEFAULT_TIMEOUT,
      );
      socketRequest.destroy();
      // print('Internet is connected');

      /// As internet is available, if there is any error dialog showing, then dismiss it
      /// and also clear the timer, stop the _rechekingInternet time period
      if (isErrorDialogShown) {
        _timer?.cancel();
        _rechekingInternet = false;
        isErrorDialogShown = false;
        Get.back();
      }
      return isOnline = true;
    } catch (e) {
      socketRequest?.destroy();
      isErrorDialogShown == false ? getErrorDialog() : null;
      // print('Internet is not connected');
      return isOnline = false;
    }
  }

  /// This is the method that will be called to recheck the internet connection
  Future<void> recheckInternet() async {
    _rechekingInternet = true;
    switch (isOnline) {
      case true:
        break;
      case false:
        _timer?.cancel();

        /// If internet is not available, then check for internet connection after 10 seconds repeatedly
        _timer = Timer.periodic(Duration(seconds: 10), (timer) async {
          // print("Time: ${DateTime.now()}");
          isErrorDialogShown == false ? getErrorDialog() : null;
          await checkInternetConnection();
        });
        break;
    }
  }

  // void disposeStream() => _controller.close();

  /// This is the method that will be called to show the error dialog
  void getErrorDialog() {
    isErrorDialogShown = true;
    Get.dialog(
        PopScope(
          onPopInvokedWithResult: (didPop, result) => () async {
            if (didPop) {
              return;
            }
          },
          child: AppDialog(
            isDismissible: false,
            child: Center(
              child: (Column(
                children: [
                  Image.asset(
                    ImageConstants.NO_INTERNET,
                    fit: BoxFit.fitWidth,
                  ),
                  SpaceVerticalSmall(),
                  Text("no_internet".tr),
                  SpaceVerticalSmall(),
                  Text("no_internet_message".tr),
                  SpaceVerticalMedium(),
                ],
              )),
            ),
          ),
        ),
        barrierDismissible: false);
  }
}
