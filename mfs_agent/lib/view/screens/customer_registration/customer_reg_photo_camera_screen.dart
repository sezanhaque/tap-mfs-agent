import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_image/flutter_native_image.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:image/image.dart' as img;
import 'package:image/image.dart';
import 'package:mfs_agent/controller/customer_onboarding_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/commonComponents/title_text.dart';
import 'package:path_provider/path_provider.dart';

class CustomerRegPhotoCameraScreen extends StatefulWidget {
  CustomerRegPhotoCameraScreen({Key key}) : super(key: key);

  List<CameraDescription> cameras;

  @override
  _CustomerRegPhotoCameraScreenState createState() =>
      _CustomerRegPhotoCameraScreenState();
}

class _CustomerRegPhotoCameraScreenState
    extends State<CustomerRegPhotoCameraScreen> {
  CameraController _controller;
  Future<void> _initializeControllerFuture;
  int selectedCamera = 0; //getting the back camera

  final int _initialOriginX = 250;
  final int _initialOriginY = 180;
  final int _initialWidth = 700;
  final int _initialHeight = 700;

  initializeCamera(int cameraIndex) async {
    _controller = CameraController(
      widget.cameras[cameraIndex],
      ResolutionPreset.veryHigh,
      enableAudio: false,
    );
    _controller.setFlashMode(FlashMode.off);

    _initializeControllerFuture = _controller.initialize();
  }

  @override
  void initState() {
    widget.cameras = Get.find<CustomerOnboardingController>().cameras;
    initializeCamera(selectedCamera);
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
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
                        return CameraPreview(_controller);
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
                        Navigator.pop(context);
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
                              height: (SizeConfig.screenWidth) * 0.2,
                            ),
                            TitleText(
                              text: 'tap_to_focus'.tr,
                              color: Colors.white,
                            ),
                            SizedBox(
                              height: (SizeConfig.screenWidth) * 0.7,
                            ),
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
                    height: SizeConfig.screenHeight * .2, // 180.0,
                    padding: EdgeInsets.all(20.0),
                    //color: Color.fromRGBO(00, 00, 00, 0.7),
                    child: Align(
                      alignment: Alignment.center,
                      child: Material(
                        color: Colors.transparent,
                        child: Column(
                          children: [
                            Obx(
                              () => onboardController.isCameraInProcess.value
                                  ? CircularProgressIndicator()
                                  : GestureDetector(
                                      onTap: () {
                                        captureImage(onboardController);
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
                            TitleText(
                              text: 'tap_to_take_photo'.tr,
                              color: Colors.white,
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

  captureImage(CustomerOnboardingController onboardController) {
    onboardController.isCameraInProcess.value = true;
    _controller.takePicture().then(
      (file) async {
        final bytes = await File(file.path).readAsBytes();
        final img.Image image = img.decodeImage(bytes);

        int originX = getOriginX(_initialOriginX, image.height);
        int originY = getOriginY(_initialOriginY, image.width);
        int newWidth = getNewWidth(_initialWidth, image.height);
        int newHeight = getNewHeight(_initialHeight, image.width);

        File croppedFile = await FlutterNativeImage.cropImage(
          file.path,
          originX,
          originY,
          newWidth,
          newHeight,
        );

        onboardController.customerImageFile = croppedFile;
        onboardController.isCameraInProcess.value = false;
        Get.toNamed(
          RouteHelper.getCustomerRegImagePreviewRoute(
            AppConstants.REG_IMAGE_TYPE_CUSTOMER,
          ),
        );

        /*
        * This portion takes the cropped imageFile and converts it to an image,
        * then flips the image. */

        /*final croppedBytes = await File(croppedFile.path).readAsBytes();
        final img.Image croppedImage = img.decodeImage(croppedBytes);

        final img.Image flippedImage = img.flip(
          croppedImage,
          img.Flip.horizontal,
        );

        Directory appDocDirectory = await getApplicationDocumentsDirectory();

        new Directory(
          appDocDirectory.path + '/' + 'dir',
        ).create(recursive: true)
            // The created directory is returned as a Future.
            .then(
          (Directory directory) async {
            final File newFlippedFile =
                await File(directory.path + "customerSelfie.png").writeAsBytes(
              encodePng(
                flippedImage,
              ),
            );

            onboardController.customerImageFile = newFlippedFile;
            onboardController.isCameraInProcess.value = false;
            Get.toNamed(
              RouteHelper.getCustomerRegImagePreviewRoute(
                AppConstants.REG_IMAGE_TYPE_CUSTOMER,
              ),
            );
          },
        );*/
      },
    );
  }
}

class InvertedCircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return new Path()
      // ..addOval(new Rect.fromCircle(
      //     center: new Offset(size.width / 2, size.height / 2),
      //     radius: size.width * 0.45))
      ..addRect(
          new Rect.fromLTWH(80, 150, size.width - 160, (size.width - 160)))
      ..addRect(new Rect.fromLTWH(0.0, 0.0, size.width, size.height))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

int getOriginX(int initialX, int width) {
  int value = (initialX * width) ~/ 1920;
  print("Calculated OriginX => $value");
  return value;
}

int getOriginY(int initialY, int height) {
  int value = (initialY * height) ~/ 1080;
  print("Calculated OriginY => $value");
  return value;
}

int getNewWidth(int initialWidth, int width) {
  int value = (initialWidth * width) ~/ 1920;
  print("Calculated New Width => $value");
  return value;
}

int getNewHeight(int initialHeight,int height) {
  int value = (initialHeight * height) ~/ 1080;
  print("Calculated New height => $value");
  return value;
}
