import 'dart:async';
import 'dart:io';

import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InternetController extends GetxController {
  final Connectivity connectivity;
  final SharedPreferences sharedPreferences;

  Timer _timer;
  bool isOnline = false;
  bool _firstTime = true;

  /// If already one Error Dialog is showing, then don't show another one
  bool isErrorDialogShown = false;

  static const int DEFAULT_PORT = 53;
  static const Duration DEFAULT_TIMEOUT = const Duration(seconds: 5);
  static InternetAddress DEFAULT_HOST = InternetAddress('8.8.8.8');

  //This is how we'll allow subscribing to connection changes
  // StreamController _controller = new StreamController.broadcast();

  InternetController(
      {@required this.connectivity, @required this.sharedPreferences});

  Future<void> initialize() async {
    /// If this is first time, then check for internet connection after 10 seconds to load the app
    /// If it's not then immediately check the connection status
    _firstTime
        ? Future.delayed(Duration(seconds: 10), () async {
            await connectivity.checkConnectivity().then((result) {
              _checkConnectionStatus(result: result);
            }).then((_) {
              _firstTime = false;
            });
          })
        : await connectivity.checkConnectivity().then((result) {
            _checkConnectionStatus(result: result);
          }).then((_) {
            _firstTime = false;
          });

    /// Listen to connection changes
    connectivity.onConnectivityChanged.listen((result) {
      _checkConnectionStatus(result: result);
    });
  }

  /// This is the method that will be called to check the connection status
  Future<void> _checkConnectionStatus(
      {@required ConnectivityResult result}) async {
    if (result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile) {
      await checkInternetConnection();
    } else {
      isOnline = false;
      isErrorDialogShown == false ? getErrorDialog() : null;
      !_firstTime ? await recheckInternet() : null;
    }
    if (isOnline) {
      isErrorDialogShown = false;
      Get.back();
    }
  }

  /// This is the method that will be called to check the internet connection
  Future<void> checkInternetConnection() async {
    // print("is online: $isOnline");
    if (!isOnline) {
      Socket socketRequest;
      try {
        socketRequest = await Socket.connect(
          DEFAULT_HOST,
          DEFAULT_PORT,
          timeout: DEFAULT_TIMEOUT,
        );
        socketRequest?.destroy();
        isOnline = true;
        // print('Internet is connected');
      } catch (e) {
        socketRequest?.destroy();
        isOnline = false;
        isErrorDialogShown == false ? getErrorDialog() : null;
        // print('Internet is not connected');
      }
    }
    if (isOnline && isErrorDialogShown) {
      _timer?.cancel();
      Get.back();
    }
  }

  /// This is the method that will be called to recheck the internet connection
  Future<void> recheckInternet() async {
    switch (isOnline) {
      case true:
        break;
      case false:

        /// If internet is not available, then check for internet connection after 10 seconds repeatedly
        _timer = Timer.periodic(Duration(seconds: 10), (timer) {
          // print("Time: ${DateTime.now()}");
          if (isOnline) {
            timer.cancel();
          } else {
            checkInternetConnection();
          }
        });
        break;
    }
  }

  // void disposeStream() => _controller.close();

  /// This is the method that will be called to show the error dialog
  void getErrorDialog() {
    isErrorDialogShown = true;
    Get.dialog(
        WillPopScope(
          onWillPop: () {},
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
                  Text('No internet connection found.'),
                  SpaceVerticalSmall(),
                  Text('Check your connection or Try again.'),
                  SpaceVerticalMedium(),
                ],
              )),
            ),
          ),
        ),
        barrierDismissible: false);
  }
}
