import 'dart:async';
import 'dart:io';

import 'package:connectivity/connectivity.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:mfs_agent/view/commonComponents/confirm_dialog.dart';

class CheckInternetConnectivity {
  CheckInternetConnectivity._();
  static final _instance = CheckInternetConnectivity._();

  //This is what's used to retrieve the instance through the app
  static CheckInternetConnectivity get instance => _instance;

  //flutter_connectivity
  final Connectivity _connectivity = Connectivity();

  //This is how we'll allow subscribing to connection changes
  StreamController _controller = new StreamController.broadcast();

  Stream get connectionChange => _controller.stream;

  // void initialize() async {
  //   ConnectivityResult result = await _connectivity.checkConnectivity();
  //   _checkInternetStatus(result);
  //   _connectivity.onConnectivityChanged.listen((result) {
  //     _checkInternetStatus(result);
  //   });
  // }

  // void _checkInternetStatus(ConnectivityResult result) async {
  //   bool isOnline = false;
  //   try {
  //     await InternetAddress.lookup('google.com').then((value) => {
  //           if (value.isNotEmpty && value[0].rawAddress.isNotEmpty)
  //             {isOnline = true}
  //           else
  //             {isOnline = false}
  //         });
  //   } on SocketException catch (_) {
  //     isOnline = false;
  //   }
  //   _controller.sink.add({result: isOnline});
  // }
  // void initialize() async {
  //   ConnectivityResult result = await _connectivity.checkConnectivity();
  //   _checkInternetStatus(result);
  //   _connectivity.onConnectivityChanged.listen((result) {
  //     _checkInternetStatus(result);
  //   });
  // }

  void initialize() async {
    ConnectivityResult result = await _connectivity.checkConnectivity();
    _checkInternetStatus(result);
    _connectivity.onConnectivityChanged.listen((result) {
      _checkInternetStatus(result);
    });
  }

  void _checkInternetStatus(ConnectivityResult result) async {
    bool isOnline = false;
    print("Connectivity result: $result");
    if (result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile) {
      try {
        await InternetAddress.lookup('google.com').then((value) => {
              if (value.isEmpty && value[0].rawAddress.isEmpty)
                {
                  isOnline = false,
                  Get.dialog(ConfirmDialog(
                    text: 'No Internet',
                  ))
                }
              else
                isOnline = true
            });
      } on SocketException catch (_) {
        isOnline = false;
        Get.dialog(ConfirmDialog(
          text: 'No Internet',
        ));
      }
    } else {
      isOnline = false;
      Get.dialog(ConfirmDialog(
        text: 'No Internet',
      ));
    }
    print("Internet : ${isOnline ? 'Connected' : 'Not Connected'}");
  }

  void disposeStream() => _controller.close();
}
