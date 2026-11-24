// import 'dart:developer';
// import 'package:agentapp/helper/ui_utils.dart';
// import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
// import 'package:flutter/material.dart';
// import 'package:qr_code_scanner/qr_code_scanner.dart';
// import 'package:get/get.dart';

// class QrReaderScreen extends StatefulWidget {
//   const QrReaderScreen({super.key});

//   @override
//   State<StatefulWidget> createState() => _QrReaderScreenState();
// }

// class _QrReaderScreenState extends State<QrReaderScreen> {
//   Barcode? result;
//   QRViewController? controller;
//   final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');

//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   void reassemble() {
//     super.reassemble();
//     if (GetPlatform.isAndroid) {
//       controller?.pauseCamera(); // Null-safe check
//     }
//     controller?.resumeCamera(); // Null-safe check
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         children: <Widget>[
//           Expanded(flex: 4, child: _buildQrView(context)),
//         ],
//       ),
//     );
//   }

//   Widget _buildQrView(BuildContext context) {
//     // Adjust scan area size based on device dimensions
//     var scanArea = (MediaQuery.of(context).size.width < 400 ||
//             MediaQuery.of(context).size.height < 400)
//         ? 150.0
//         : 300.0;

//     return QRView(
//       key: qrKey,
//       onQRViewCreated: _onQRViewCreated,
//       overlay: QrScannerOverlayShape(
//         borderColor: Colors.red,
//         borderRadius: 10,
//         borderLength: 30,
//         borderWidth: 10,
//         cutOutSize: scanArea,
//       ),
//       onPermissionSet: (ctrl, p) => _onPermissionSet(context, ctrl, p),
//     );
//   }

//   void _onQRViewCreated(QRViewController controller) {
//     setState(() {
//       this.controller = controller;
//     });

//     controller.scannedDataStream.listen((scanData) {
//       setState(() {
//         result = scanData;
//         if (result != null) {
//           controller.pauseCamera(); // Pause the camera after scanning
//           Get.back(result: result!.code); // Return the scanned QR code
//         }
//       });
//     });
//   }

//   void _onPermissionSet(BuildContext context, QRViewController ctrl, bool p) {
//     log('${DateTime.now().toIso8601String()}_onPermissionSet $p');
//     if (!p) {
//       Get.back(); // Exit if camera permission is not granted
//       showSnackBar(
//           message: "camera_permission_denied".tr,
//           type: SnackbarType.Failed.index,
//           position: SnackPosition.TOP);
//     }
//   }

//   @override
//   void dispose() {
//     controller?.dispose(); // Dispose of the QRView controller
//     super.dispose();
//   }
// }

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../helper/ui_utils.dart';
import '../../commonComponents/custom_snackbar.dart';

class QrReaderScreen extends StatefulWidget {
  const QrReaderScreen({super.key});

  @override
  State<QrReaderScreen> createState() => _QrReaderScreenState();
}

class _QrReaderScreenState extends State<QrReaderScreen> {
  final MobileScannerController controller = MobileScannerController();

  /// False once this screen starts closing, so it never pops the route below.
  bool get _isOpen => mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  @override
  void reassemble() {
    super.reassemble();
    if (GetPlatform.isAndroid) {
      controller.stop();
    }
    controller.start();
  }

  void _closeWithError(String message) {
    if (_isOpen) {
      Get.back();
      showSnackBar(
        message: message,
        type: SnackbarType.Failed.index,
        position: SnackPosition.TOP,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var scanArea =
        (MediaQuery.of(context).size.width < 400 ||
            MediaQuery.of(context).size.height < 400)
        ? 150.0
        : 300.0;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: MobileScanner(
              controller: controller,
              fit: BoxFit.cover,
              scanWindow: Rect.fromCenter(
                center: MediaQuery.of(context).size.center(Offset.zero),
                width: scanArea,
                height: scanArea,
              ),
              overlayBuilder: (context, constraints) {
                return Center(
                  child: Container(
                    width: scanArea,
                    height: scanArea,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.red, width: 4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              errorBuilder: (context, error) {
                log("Scanner error: $error");
                final String message =
                    error.errorCode == MobileScannerErrorCode.permissionDenied
                    ? "camera_permission_denied".tr
                    : "camera_unavailable".tr;
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _closeWithError(message),
                );
                return Center(
                  child: Text(
                    message,
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              },
              onDetect: (capture) {
                if (!_isOpen || capture.barcodes.isEmpty) return;
                final code = capture.barcodes.first.rawValue;
                if (code != null) {
                  controller.stop();
                  Get.back(result: code); // return scanned result
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
