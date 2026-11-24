import 'dart:io';

import 'package:agentapp/controller/registration_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/image_util.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:image/image.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class RegSelfieCameraScreen extends StatefulWidget {
  const RegSelfieCameraScreen({super.key});

  @override
  RegSelfieCameraScreenState createState() => RegSelfieCameraScreenState();
}

class RegSelfieCameraScreenState extends State<RegSelfieCameraScreen> {
  List<CameraDescription>? cameras;
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  late final PermissionStatus _cameraPermissionStatus;
  int selectedCamera = 1;

  final int _initialOriginX = 850;
  final int _initialOriginY = 180;
  final int _initialWidth = 700;
  final int _initialHeight = 700;

  Future<void> initializeCamera(int cameraIndex) async {
    _cameraPermissionStatus = await Permission.camera.status;
    if (!mounted) return;

    if (cameras == null || cameras!.isEmpty) {
      Get.back();
      showSnackBar(
        message: "camera_unavailable".tr,
        type: SnackbarType.Failed.index,
        position: SnackPosition.TOP,
      );
      return;
    }
    if (cameraIndex >= cameras!.length) cameraIndex = 0;

    if (_cameraPermissionStatus.isGranted) {
      _controller = CameraController(
        cameras![cameraIndex],
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );

      _initializeControllerFuture = _controller!.initialize();
      setState(() {
        Get.find<RegistrationController>().isCameraInProcess.value = false;
      });
    } else if (_cameraPermissionStatus.isDenied) {
      getCameraDisclosure(
        onAccept: () async {
          await Permission.camera.request().then((PermissionStatus status) {
            if (!mounted) return;
            if (status.isGranted) {
              // Get.back(); // Closed the camera disclosure dialog.
              _controller = CameraController(
                cameras![cameraIndex],
                ResolutionPreset.veryHigh,
                enableAudio: false,
              );

              _initializeControllerFuture = _controller!.initialize();
              setState(() {
                Get.find<RegistrationController>().isCameraInProcess.value =
                    false;
              });
            } else if (status.isDenied) {
              Get.back(closeOverlays: true);
              showSnackBar(
                message: "camera_permission_denied".tr,
                type: SnackbarType.Failed.index,
                position: SnackPosition.TOP,
              );
            } else if (status.isPermanentlyDenied) {
              Get.back(closeOverlays: true);
              showSnackBar(
                message: "camera_permission_permanently_denied".tr,
                type: SnackbarType.Failed.index,
                position: SnackPosition.TOP,
              );
            }
          });
        },
        onDecline: () {
          if (mounted) Get.back(closeOverlays: true);
        },
      );
    } else if (_cameraPermissionStatus.isPermanentlyDenied) {
      Get.back();

      showSnackBar(
        message: "camera_permission_permanently_denied".tr,
        type: SnackbarType.Failed.index,
        position: SnackPosition.TOP,
      );
    }
  }

  @override
  void initState() {
    cameras = Get.find<RegistrationController>().cameras;
    initializeCamera(selectedCamera);
    super.initState();
  }

  @override
  void dispose() {
    if (_controller != null) {
      _controller!.dispose();
    }

    /// make the camera shutter button progress into false state
    /// so that if we comeback to the screen we can start it again.
    Get.find<RegistrationController>().isCameraInProcess.value = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<RegistrationController>(
        builder: (regController) {
          return Scaffold(
            body: Stack(
              alignment: FractionalOffset.center,
              children: [
                Positioned.fill(
                  child: FutureBuilder<void>(
                    future: _initializeControllerFuture,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            "camera_unavailable".tr,
                            style: const TextStyle(color: Colors.white),
                          ),
                        );
                      }
                      if (snapshot.connectionState == ConnectionState.done) {
                        // If the Future is complete, display the preview.
                        _controller!.setFlashMode(FlashMode.off);
                        return CameraPreview(_controller!);
                      } else {
                        // Otherwise, display a loading indicator.
                        return const Center(child: CircularProgressIndicator());
                      }
                    },
                  ),
                ),
                IgnorePointer(
                  child: ClipPath(
                    clipper: InvertedCircleClipper(),
                    child: Container(
                      color: Colors.black, // new Color.fromRGBO(0, 0, 0, 0.5),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: AppLeftPadding,
                      right: AppRightPadding,
                      top: 40,
                    ),
                    child: CustomIconButton(
                      icon: Icons.arrow_back,
                      color: Colors.white,
                      onPressed: () {
                        Get.back();
                      },
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: double.infinity,
                    height: SizeConfig.screenHeight,
                    padding: EdgeInsets.all(20.0),
                    //color: Color.fromRGBO(00, 00, 00, 0.7),
                    child: Align(
                      alignment: Alignment.center,
                      child: Material(
                        color: Colors.transparent,
                        child: Column(
                          children: [
                            SizedBox(height: SizeConfig.screenWidth! * 0.2),
                            TitleText(
                              text: 'tap_to_focus'.tr,
                              color: Colors.white,
                            ),
                            SizedBox(height: SizeConfig.screenWidth! * 0.9),
                            TitleText(
                              text: 'position_face'.tr,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    height: SizeConfig.screenHeight! * .2, // 180.0,
                    padding: EdgeInsets.all(20.0),
                    //color: Color.fromRGBO(00, 00, 00, 0.7),
                    child: Align(
                      alignment: Alignment.center,
                      child: Material(
                        color: Colors.transparent,
                        child: Column(
                          children: [
                            Obx(
                              () => regController.isCameraInProcess.value
                                  ? CircularProgressIndicator()
                                  : GestureDetector(
                                      onTap: () async =>
                                          await captureImage(regController),
                                      child: Container(
                                        height: getProportionateScreenHeight(
                                          70,
                                        ),
                                        width: getProportionateScreenHeight(70),
                                        padding: EdgeInsets.all(1.5),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          border: Border.all(
                                            //width: 1.5,
                                            color: Colors.white,
                                            width: 5,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                            ),
                            SizedBox(height: 10),
                            Flexible(
                              flex: 1,
                              child: TitleText(
                                text: 'tap_to_take_photo'.tr,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> captureImage(RegistrationController regController) async {
    regController.isCameraInProcess.value = true;
    await _controller!.takePicture().then((file) async {
      final capturedBytes = await File(file.path).readAsBytes();

      final img.Image capturedImage = img.decodeImage(capturedBytes)!;

      int originX = ImageUtil.getOriginX(_initialOriginX, capturedImage.height);
      int originY = ImageUtil.getOriginY(_initialOriginY, capturedImage.width);
      int newWidth = ImageUtil.getNewWidth(_initialWidth, capturedImage.height);
      int newHeight = ImageUtil.getNewHeight(
        _initialHeight,
        capturedImage.width,
      );

      if (originX + newWidth > capturedImage.height) {
        newWidth = capturedImage.height - originX;
      }

      if (originY + newHeight > capturedImage.width) {
        newHeight = capturedImage.width - originY;
      }

      // Crop the image using the image package
      img.Image croppedTempImage = img.copyCrop(
        capturedImage,
        y: originY,
        x: originX,
        width: newWidth,
        height: newHeight,
      );

      // Convert the cropped image back to bytes
      final croppedBytesImage = img.encodeJpg(croppedTempImage);

      // Save the cropped image to a temporary file
      final tempDir = await getTemporaryDirectory();
      final croppedFile = File(
        '${tempDir.path}/cropped_image_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await croppedFile.writeAsBytes(croppedBytesImage);

      final croppedBytes = await File(croppedFile.path).readAsBytes();
      final img.Image croppedImage = img.decodeImage(croppedBytes)!;

      final img.Image flippedImage = img.flip(
        croppedImage,
        direction: FlipDirection.horizontal,
      );

      Directory appDocDirectory = await getApplicationDocumentsDirectory();

      Directory('${appDocDirectory.path}/dir').create(recursive: true)
      // The created directory is returned as a Future.
      .then((Directory directory) async {
        final File newFlippedFile = await File(
          "${directory.path}/${DateTime.now().millisecondsSinceEpoch}_tapSelfie.png",
        ).writeAsBytes(encodePng(flippedImage));

        regController.selfieImageFile = newFlippedFile;
        regController.isCameraInProcess.value = false;
        Get.toNamed(
          RouteHelper.getRegImagePreviewRoute(
            AppConstants.REG_IMAGE_TYPE_SELFIE,
          ),
        );
      });
    });
  }
}

class InvertedCircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      // ..addOval(new Rect.fromCircle(
      //     center: new Offset(size.width / 2, size.height / 2),
      //     radius: size.width * 0.45))
      ..addRect(Rect.fromLTWH(50, 150, size.width - 100, (size.width - 100)))
      ..addRect(Rect.fromLTWH(0.0, 0.0, size.width, size.height))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
