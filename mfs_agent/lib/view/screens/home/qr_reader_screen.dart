import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';

class QrReaderScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _QrReaderScreenState();
}

class _QrReaderScreenState extends State<QrReaderScreen> {
  Barcode? result;
  QRViewController? controller;
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');

  @override
  void initState() {
    super.initState();
    // _checkCameraPermission(); // Check for camera permission at the start
  }

  Future<void> _checkCameraPermission() async {
    if (await Permission.camera.isGranted) {
      // Permission already granted, initialize QR view
      _initializeQRView();
    } else {
      // Request permission if not granted
      PermissionStatus status = await Permission.camera.request();
      if (status.isGranted) {
        // Initialize QR view if permission granted
        _initializeQRView();
      } else {
        // Handle case where permission is denied
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Camera permission is required to scan QR codes')),
        );
        Get.back(); // Exit screen if permission is not granted
      }
    }
  }

  void _initializeQRView() {
    setState(() {}); // Trigger a rebuild to initialize the QR scanner
  }

  @override
  void reassemble() {
    super.reassemble();
    if (GetPlatform.isAndroid) {
      controller?.pauseCamera(); // Null-safe check
    }
    controller?.resumeCamera(); // Null-safe check
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          Expanded(flex: 4, child: _buildQrView(context)),
        ],
      ),
    );
  }

  Widget _buildQrView(BuildContext context) {
    // Check if camera permission is granted before rendering QRView
    // if (Permission.camera.isGranted != true) {
    //   return Center(
    //       child: Text('Camera permission is required to scan QR codes'));
    // }

    // Adjust scan area size based on device dimensions
    var scanArea = (MediaQuery.of(context).size.width < 400 ||
            MediaQuery.of(context).size.height < 400)
        ? 150.0
        : 300.0;

    return QRView(
      key: qrKey,
      onQRViewCreated: _onQRViewCreated,
      overlay: QrScannerOverlayShape(
        borderColor: Colors.red,
        borderRadius: 10,
        borderLength: 30,
        borderWidth: 10,
        cutOutSize: scanArea,
      ),
      onPermissionSet: (ctrl, p) => _onPermissionSet(context, ctrl, p),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    setState(() {
      this.controller = controller;
    });

    controller.scannedDataStream.listen((scanData) {
      setState(() {
        result = scanData;
        if (result != null) {
          controller.pauseCamera(); // Pause the camera after scanning
          Get.back(result: result!.code); // Return the scanned QR code
        }
      });
    });
  }

  void _onPermissionSet(BuildContext context, QRViewController ctrl, bool p) {
    log('${DateTime.now().toIso8601String()}_onPermissionSet $p');
    if (!p) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No camera permission')),
      );
      Get.back(); // Exit if camera permission is not granted
    }
  }

  @override
  void dispose() {
    controller?.dispose(); // Dispose of the QRView controller
    super.dispose();
  }
}
