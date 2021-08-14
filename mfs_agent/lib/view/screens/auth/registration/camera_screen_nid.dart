import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_image/flutter_native_image.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/screens/commonComponents/custom_icon_button.dart';
import 'package:mfs_agent/view/screens/commonComponents/title_text.dart';

class CameraScreen extends StatefulWidget {
  CameraScreen({Key key, this.cameras}) : super(key: key);

  final List<CameraDescription> cameras;

  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController _controller;
  Future<void> _initializeControllerFuture;
  int selectedCamera = 0;
  List<File> capturedImages = [];

  initializeCamera(int cameraIndex) async {
    _controller = CameraController(
      widget.cameras[cameraIndex],
      ResolutionPreset.veryHigh,
    );

    _initializeControllerFuture = _controller.initialize();
  }

  @override
  void initState() {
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
    return SafeArea(
      child: GetBuilder<RegistrationController>(
        builder: (regController) {
          return Scaffold(
            body: Stack(
              alignment: FractionalOffset.center,
              children: [
                new Positioned.fill(
                  child: new AspectRatio(
                    aspectRatio: 3 / 2,
                    /*_controller.value.aspectRatio,*/
                    child: FutureBuilder<void>(
                      future: _initializeControllerFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          // If the Future is complete, display the preview.
                          return CameraPreview(_controller);
                        } else {
                          // Otherwise, display a loading indicator.
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                      },
                    ),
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
                Positioned(
                  top: 0,
                  left: 0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          left: AppLeftPadding,
                          right: AppRightPadding,
                          top: 40,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomIconButton(
                              icon: Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 30,
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          left: 50,
                          right: 50,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: Colors.grey,
                          ),
                          padding: EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 50,
                          ),
                          child: TitleText(
                            text:
                                "Step 1: Take a photo of the\n front portion of your NID card",
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 30,
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal:
                              MediaQuery.of(context).size.width / 2 - 50,
                          //vertical: 50,
                        ),
                        child: TitleText(
                          text: 'Tap to focus',
                          color: Colors.white,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: (250 +
                              (MediaQuery.of(context).size.width - 100) * 0.01),
                          left: 60,
                        ),
                        child: TitleText(
                          text: 'Place your NID card within the frame',
                          color: Colors.white,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: (150 +
                              (MediaQuery.of(context).size.width - 100) * 0.01),
                          left: 150,
                        ),
                        child: Obx(
                          () => regController.isCameraInProcess.value
                              ? CircularProgressIndicator()
                              : InkWell(
                                  onTap: () {
                                    captureImage(regController);
                                  },
                                  child: Container(
                                    height: 70,
                                    width: 70,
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
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: (00 +
                              (MediaQuery.of(context).size.width - 100) * 0.01),
                          left: 120,
                        ),
                        child: TitleText(
                          text: 'Tap to take a photo',
                          color: Colors.white,
                        ),
                      ),
                    ],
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
    _controller.takePicture().then((file) async {
      File croppedFile =
          await FlutterNativeImage.cropImage(file.path, 500, 200, 600, 700);
      regController.nidFrontImageFile = croppedFile;
      regController.isCameraInProcess.value = false;
      Get.toNamed(RouteHelper.getRegImagePreviewRoute(
          AppConstants.REG_IMAGE_TYPE_NID_FRONT));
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
          50, 250, size.width - 100, (size.width - 100) * 0.7))
      ..addRect(new Rect.fromLTWH(0.0, 0.0, size.width, size.height))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
