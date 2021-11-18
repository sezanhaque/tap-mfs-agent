import 'dart:async';
import 'dart:io';

import 'package:connectivity/connectivity.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';

class CheckInternetConnectivity {
  CheckInternetConnectivity._();
  static final _instance = CheckInternetConnectivity._();
  bool isOnline = false;

  /// If already one Error Dialog is showing, then don't show another one
  bool isErrorDialogShown = false;

  static const int DEFAULT_PORT = 53;
  static const Duration DEFAULT_TIMEOUT = const Duration(seconds: 10);
  static InternetAddress DEFAULT_HOST = InternetAddress('8.8.8.8');

  //This is what's used to retrieve the instance through the app
  static CheckInternetConnectivity get instance => _instance;

  //flutter_connectivity
  final Connectivity _connectivity = Connectivity();

  //This is how we'll allow subscribing to connection changes
  StreamController _controller = new StreamController.broadcast();

  Stream get connectionChange => _controller.stream;

  void initialize() async {
    await _connectivity.checkConnectivity().then((result) {
      _checkInternetStatus(result);
    });
    _connectivity.onConnectivityChanged.listen((result) {
      _checkInternetStatus(result);
    });
  }

  void _checkInternetStatus(ConnectivityResult result) async {
    if (result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile) {
      Socket socketRequest;
      try {
        socketRequest = await Socket.connect(
          DEFAULT_HOST,
          DEFAULT_PORT,
          timeout: DEFAULT_TIMEOUT,
        );
        socketRequest?.destroy();
        isOnline = true;
      } catch (e) {
        socketRequest?.destroy();
        isOnline = false;
        isErrorDialogShown == false ? getErrorDialog() : null;
      }
    } else {
      isOnline = false;
      isErrorDialogShown == false ? getErrorDialog() : null;
    }
    if (isOnline) {
      isErrorDialogShown = false;
      Get.back();
    }
    // print("Internet : ${isOnline ? 'Connected' : 'Not Connected'}");
  }

  void disposeStream() => _controller.close();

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
