import 'dart:async';
import 'dart:io';

import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

/// Network Service Controller to check if the device is connected to internet
class NetworkServiceController extends GetxController implements GetxService {
  /// If the device is connected to internet or not
  bool isConnected = false;

  /// If the device is connected to VPN or not
  bool isVpnConnected = false;
  bool isVpnDialogOpen = false;

  /// If the No Internet dialog is open or not
  bool isDialogOpen = false;

  Timer? _timer;
  final Connectivity connectivity = new Connectivity();
  Socket? socket;

  /// This Timer is for Socket timeout and Time period
  static const TIMER_DURATION = Duration(seconds: 10);
  static const int port = 53;
  static final InternetAddress host = InternetAddress('8.8.8.8');

  static final NetworkServiceController _instance =
      NetworkServiceController._internal();

  factory NetworkServiceController() => _instance;
  NetworkServiceController._internal();

  @override
  void onInit() {
    print("onInit of NetworkServiceController");

    super.onInit();
    _startMonitoring();
    _checkInternetConnection();
  }

  @override
  void onClose() {
    _timer?.cancel();
    socket?.destroy();
    super.onClose();
  }

  /// Start listening the connectivity status change of the device.
  /// If the status changes then check the internet
  void _startMonitoring() {
    print("On _startMonitoring ${DateTime.now()}");

    connectivity.onConnectivityChanged
        .listen((List<ConnectivityResult> result) async {
      await _checkInternetConnection();
    });
  }

  /// Check Wifi / Mobile Data connection using connectivity package
  ///
  /// If the result is none then call _notConnected function to show
  /// the dialog and timer
  ///
  /// Else check if we can reach host because we are checking if we are
  /// actually connected to the internet by opening a socket request to
  /// google public DNS 8.8.8.8
  Future<void> _checkInternetConnection() async {
    await connectivity
        .checkConnectivity()
        .then((List<ConnectivityResult> connectivityResult) async {
      print("Result: $connectivityResult");

      if (connectivityResult.contains(ConnectivityResult.none)) {
        _notConnected();
        return;
      } else if (connectivityResult.contains(ConnectivityResult.vpn)) {
        print("VPN Connected.");
        isVpnConnected = true;
        if (!isVpnDialogOpen) _showVpnConnectedDialog();
      } else {
        if (isVpnConnected && isVpnDialogOpen) {
          print("VPN disconnected");
          isVpnConnected = false;
          isVpnDialogOpen = false;
          Get.back();
        }
        print(
            "Checking if it has internet from checkInternetConnection ${DateTime.now()}");
        _getHost();
      }
    });
  }

  /// If internet is connected we are removing
  /// the no internet dialog and canceling timer.
  void _connectedToInternet() {
    print("Connected to internet ${DateTime.now()}");

    isConnected = true;
    if (isDialogOpen) {
      isDialogOpen = false;
      Get.back();
    }
    if (_timer != null) {
      _cancelTimer();
    }
  }

  /// If the device is not connected to internet
  /// we are showing no internet dialog and starting timer.
  void _notConnected() {
    print("Not Connected to internet ${DateTime.now()}");

    isConnected = false;
    if (!isDialogOpen) {
      _showNoInternetDialog();
    }
    if (_timer == null) {
      _startTimer();
    }
  }

  /// Trying to get the host.
  ///
  /// If the host is reachable then we are assuming that we are connected to internet
  ///
  /// else not connected to internet
  void _getHost() async {
    await _isHostReachable().then((bool value) {
      print("Timer in _isHostReachable ${_timer?.hashCode} ${DateTime.now()}");

      if (value) {
        _connectedToInternet();
      } else {
        _notConnected();
      }
    });
  }

  /// Function for trying to open a socket request to the Host.
  Future<bool> _isHostReachable() async {
    print("Sending socket request ${DateTime.now()}");

    try {
      socket = await Socket.connect(host, port, timeout: TIMER_DURATION)
        ..destroy();

      return true;
    } catch (e) {
      socket?.destroy();

      return false;
    }
  }

  /// Function for showing the No Internet Dialog.
  ///
  /// We have a retry button for user to check
  /// if the device is connected of not.
  ///
  /// It will call _getHost.
  void _showNoInternetDialog() {
    print("showing Dialog ${DateTime.now()}");

    Get.dialog(
      PopScope(
        onPopInvokedWithResult: (didPop, result) => () async {
          if (didPop) {
            return;
          }
        },
        child: AppDialog(
          isDismissible: false,
          child: Container(
            color: Colors.white,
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
                  TextButton(onPressed: _getHost, child: Text("retry".tr)),
                ],
              )),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    isDialogOpen = true;
  }

  /// Function for showing the VPN Dialog.
  void _showVpnConnectedDialog() {
    print("showing VPN Dialog ${DateTime.now()}");

    Get.dialog(
      PopScope(
        onPopInvokedWithResult: (didPop, result) => () async {
          if (didPop) {
            return;
          }
        },
        child: AppDialog(
          isDismissible: false,
          child: Container(
            color: Colors.white,
            child: Center(
              child: (Column(
                children: [
                  Lottie.asset(
                    ImageConstants.vpn_detected,
                    fit: BoxFit.scaleDown,
                    width: 200,
                    height: 250,
                    alignment: Alignment(0, 0),
                    animate: true,
                    repeat: true,
                  ),
                  SpaceVerticalSmall(),
                  Text("vpn_detected".tr),
                  SpaceVerticalMedium()
                ],
              )),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    isVpnDialogOpen = true;
  }

  /// Function for star a Timer for rechecking the internet after a period of time.
  void _startTimer() {
    print("Starting timer ${_timer?.hashCode} ${DateTime.now()}");

    /// if we have already a timer then cancel it.
    _cancelTimer();

    /// timer will call after the duration and it will try to get Host
    /// depending on isConnected value
    _timer = Timer.periodic(TIMER_DURATION, (timer) async {
      if (!isConnected) {
        print(
            "trying to _getHost from _timer ${timer.hashCode} ${DateTime.now()}");
        _getHost();
      } else {
        _connectedToInternet();
      }
    });
  }

  /// Function to cancel timer
  void _cancelTimer() {
    print("Canceling Timer ${_timer?.hashCode} ${DateTime.now()}");

    _timer?.cancel();
    _timer = null;
  }

  /// Function to update Internet Connection.
  ///
  /// This is mainly used when we are checking api response
  /// if the response body is null or response has error
  /// then we assume that the device is not connected to internet
  ///
  /// Then we are checking Internet Connection again.
  void updateInternetConnection() async {
    print("updateInternetConnection ${DateTime.now()}");

    await _checkInternetConnection();
  }
}
