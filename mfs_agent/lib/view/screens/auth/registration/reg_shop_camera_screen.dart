import 'dart:io';

import 'package:agentapp/controller/registration_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/image_util.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class RegShopCameraScreen extends StatefulWidget {
  RegShopCameraScreen({Key? key}) : super(key: key);

  List<CameraDescription>? cameras;

  @override
  _RegShopCameraScreenState createState() => _RegShopCameraScreenState();
}

class _RegShopCameraScreenState extends State<RegShopCameraScreen> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  int selectedCamera = 0;

  /*final int _initialOriginX = 400; //400
  final int _initialOriginY = 200;
  final int _initialWidth = 500; //500, when captured, the original is 1920
  final int _initialHeight = 600; //when captured, the original is 1080*/

  final int _initialOriginX = 400; //400
  final int _initialOriginY = 190;
  final int _initialWidth = 500; //500, when captured, the original is 1920
  final int _initialHeight = 700; //when captured, the original is 1080

  initializeCamera(int cameraIndex) async {
    final cameraPermission = Permission.camera;

    if (await cameraPermission.status.isDenied ||
        await cameraPermission.status.isPermanentlyDenied) {
      getCameraDisclosure(onAccept: () {
        _controller = CameraController(
          widget.cameras![cameraIndex],
          ResolutionPreset.veryHigh,
          enableAudio: false,
        );

        _initializeControllerFuture = _controller!.initialize();
        setState(() {
          Get.find<RegistrationController>().isCameraInProcess.value = false;
        });
        Get.back();
      }, onDecline: () {
        /// if user decline the prompt disclosure then
        /// make the camera shutter button into loading state
        /// so that user can not press the button.
        setState(() {
          Get.find<RegistrationController>().isCameraInProcess.value = true;
        });
        Get.back();
        Get.back();
      });
    } else {
      _controller = CameraController(
        widget.cameras![cameraIndex],
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );

      _initializeControllerFuture = _controller!.initialize();
      setState(() {
        Get.find<RegistrationController>().isCameraInProcess.value = false;
      });
    }
    // _controller = CameraController(
    //   widget.cameras[cameraIndex],
    //   ResolutionPreset.veryHigh,
    //   enableAudio: false,
    // );
    // // _controller.setFlashMode(FlashMode.off);

    // _initializeControllerFuture = _controller.initialize();
  }

  @override
  void initState() {
    widget.cameras = Get.find<RegistrationController>().cameras;
    initializeCamera(selectedCamera);
    super.initState();

    // WidgetsBinding.instance.addPostFrameCallback((_) async {
    //   await checkCameraPermission().then((_) {
    //     super.initState();
    //   });
    // });
  }

  Future<void> checkCameraPermission() async {
    final cameraPermission = Permission.camera;

    if (await cameraPermission.status.isDenied ||
        await cameraPermission.status.isPermanentlyDenied) {
      getCameraDisclosure(
          onAccept: () {
            widget.cameras = Get.find<RegistrationController>().cameras;
            initializeCamera(selectedCamera);
          },
          onDecline: 2);
    } else {
      widget.cameras = Get.find<RegistrationController>().cameras;
      initializeCamera(selectedCamera);
    }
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
                new Positioned.fill(
                  child: FutureBuilder<void>(
                    future: _initializeControllerFuture,
                    builder: (context, snapshot) {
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
                new IgnorePointer(
                  child: new ClipPath(
                    clipper: new InvertedCircleClipper(),
                    child: new Container(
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
                            SizedBox(
                              height: SizeConfig.screenWidth! * 0.2,
                            ),
                            TitleText(
                              text: 'tap_to_focus'.tr,
                              color: Colors.white,
                            ),
                            SizedBox(
                              height: (SizeConfig.screenWidth! - 100) * 0.8,
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: TitleText(
                                text: 'camera_shop_instruction'.tr,
                                color: Colors.white,
                                textAlign: TextAlign.center,
                              ),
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
                                      onTap: () async {
                                        captureImage(regController);
                                        // final cameraPermission =
                                        //     Permission.camera;

                                        // if (await cameraPermission
                                        //         .status.isDenied ||
                                        //     await cameraPermission
                                        //         .status.isPermanentlyDenied) {
                                        //   getCameraDisclosure(
                                        //       onAccept:
                                        //           captureImage(regController));
                                        // } else {
                                        //   captureImage(regController);
                                        // }
                                      },
                                      child: Container(
                                        height:
                                            getProportionateScreenHeight(70),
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
                            SizedBox(
                              height: 10,
                            ),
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

  captureImage(RegistrationController regController) {
    regController.isCameraInProcess.value = true;
    _controller!.takePicture().then((file) async {
      final bytes = await File(file.path).readAsBytes();
      final img.Image capturedImage = img.decodeImage(bytes)!;

      int originX = ImageUtil.getOriginX(_initialOriginX, capturedImage.height);
      int originY = ImageUtil.getOriginY(_initialOriginY, capturedImage.width);
      int newWidth = ImageUtil.getNewWidth(_initialWidth, capturedImage.height);
      int newHeight =
          ImageUtil.getNewHeight(_initialHeight, capturedImage.width);

      if (originX + newWidth > capturedImage.height)
        newWidth = capturedImage.height - originX;

      if (originY + newHeight > capturedImage.width)
        newHeight = capturedImage.width - originY;

      // Crop the image using the image package
      img.Image croppedImage = img.copyCrop(capturedImage,
          y: originY, x: originX, width: newWidth, height: newHeight);

      // Convert the cropped image back to bytes
      final croppedBytes = img.encodeJpg(croppedImage);

      // Save the cropped image to a temporary file
      final tempDir = await getTemporaryDirectory();
      final croppedFile = File(
          '${tempDir.path}/cropped_image_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await croppedFile.writeAsBytes(croppedBytes);

      regController.shopImageFile = croppedFile;
      regController.isCameraInProcess.value = false;

      regController.isShopSelectedFromCamera.value = true;
      regController.isShopSelectedFromGallery.value = false;
      Get.toNamed(RouteHelper.getRegImagePreviewRoute(
          AppConstants.REG_IMAGE_TYPE_SHOP));
    });
  }
}

class InvertedCircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return new Path()
      // ..addOval(new Rect.fromCircle(
      //     center: new Offset(size.width / 2, size.height / 2),
      //     radius: size.width * 0.45))
      ..addRect(new Rect.fromLTWH(
          50, 150, size.width - 100, (size.width - 100) * .75))
      ..addRect(new Rect.fromLTWH(0.0, 0.0, size.width, size.height))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
