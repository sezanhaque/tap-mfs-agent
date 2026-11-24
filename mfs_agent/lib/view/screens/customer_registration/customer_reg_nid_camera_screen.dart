import 'dart:io';

import 'package:agentapp/controller/customer_onboarding_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/size_config.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/image_util.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/title_text.dart';
import 'package:camera/camera.dart';
import 'package:exif/exif.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class CustomerRegNidCameraScreen extends StatefulWidget {
  const CustomerRegNidCameraScreen({super.key, this.imageType});

  final String? imageType;

  @override
  CustomerRegNidCameraScreenState createState() =>
      CustomerRegNidCameraScreenState();
}

class CustomerRegNidCameraScreenState
    extends State<CustomerRegNidCameraScreen> {
  List<CameraDescription>? cameras;
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  late final PermissionStatus _cameraPermissionStatus;

  int selectedCamera = 0;

  int _initialOriginX = 600;
  int _initialOriginY = 100;
  int _initialWidth = 650;
  int _initialHeight = 950;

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
        Get.find<CustomerOnboardingController>().isCameraInProcess.value =
            false;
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
                Get.find<CustomerOnboardingController>()
                        .isCameraInProcess
                        .value =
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
    cameras = Get.find<CustomerOnboardingController>().cameras;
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
    Get.find<CustomerOnboardingController>().isCameraInProcess.value = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SafeArea(
      child: GetBuilder<CustomerOnboardingController>(
        builder: (onboardController) {
          return Scaffold(
            body: PopScope(
              onPopInvokedWithResult: (didPop, result) => () async {
                if (didPop) {
                  return;
                }
              },
              child: Stack(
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
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                      },
                    ),
                  ),
                  IgnorePointer(
                    child: ClipPath(
                      clipper: InvertedCircleClipper(),
                      child: Container(
                        color:
                            Colors.black, // new Color.fromRGBO(0, 0, 0, 0.5),
                      ),
                    ),
                  ),
                  /*Align(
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
                          onBackPressed();
                        },
                      ),
                    ),
                  ),*/
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: double.infinity,
                      height: SizeConfig.screenHeight, //* .3, // 180.0,
                      padding: EdgeInsets.all(20.0),
                      //color: Color.fromRGBO(00, 00, 00, 0.7),
                      child: Align(
                        alignment: Alignment.center,
                        child: Material(
                          color: Colors.transparent,
                          child: Column(
                            children: [
                              SizedBox(height: SizeConfig.screenWidth! * 0.2),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: Colors.grey,
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 50,
                                ),
                                child: RichText(
                                  text: TextSpan(
                                    text:
                                        widget.imageType ==
                                            AppConstants
                                                .REG_IMAGE_TYPE_NID_FRONT
                                        ? 'Step 1: Take a photo of the\n'
                                        : 'Step 2: Take a photo of the\n',
                                    style: RichTextNormaStyle,
                                    children: [
                                      TextSpan(
                                        text:
                                            widget.imageType ==
                                                AppConstants
                                                    .REG_IMAGE_TYPE_NID_FRONT
                                            ? 'front portion '
                                            : 'back portion ',
                                        style: RichTextBoldStyle,
                                      ),
                                      TextSpan(
                                        text: 'of your NID card ',
                                        style: RichTextNormaStyle,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 30),
                              TitleText(
                                text: 'tap_to_focus'.tr,
                                color: Colors.white,
                              ),
                              SizedBox(height: SizeConfig.screenWidth! * 0.7),
                              TitleText(
                                text: 'camera_nid_instruction'.tr,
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
                                () => onboardController.isCameraInProcess.value
                                    ? CircularProgressIndicator()
                                    : GestureDetector(
                                        onTap: () async => await captureImage(
                                          onboardController,
                                        ),
                                        child: Container(
                                          height: getProportionateScreenHeight(
                                            70,
                                          ),
                                          width: getProportionateScreenHeight(
                                            70,
                                          ),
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
            ),
          );
        },
      ),
    );
  }

  Future<void> captureImage(
    CustomerOnboardingController onboardController,
  ) async {
    onboardController.isCameraInProcess.value = true;
    await _controller!.takePicture().then((file) async {
      /// we need height and width of the image, that is why we convert it to a
      // image object from file

      final bytes = await File(file.path).readAsBytes();
      final img.Image? capturedImage = img.decodeImage(bytes);

      // Get image properties using EXIF data
      final data = await readExifFromBytes(bytes);
      int height = capturedImage!.height;
      int width = capturedImage.width;

      // Print image dimensions and check for orientation
      print("Image height: $height -- Image width: $width");

      // Save the cropped image to a temporary file
      final tempDir = await getTemporaryDirectory();
      File croppedFile = File(
        '${tempDir.path}/cropped_image_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      bool isInverted = false;

      // Determine orientation
      final orientation = data['Orientation']?.values.firstAsInt();

      if (orientation == 3 || orientation == 6 || orientation == 8) {
        isInverted = true;
      }

      // then we calculate new origin points from where we'll start cropping and
      // the width and height of the portion to crop. we have to do this
      // calculation because all cameras don't produce 1080p photos,

      // Calculate new origin points for cropping based on orientation
      if (isInverted) {
        int originX = ImageUtil.getOriginX(
          _initialOriginX,
          capturedImage.height,
        );
        int originY = ImageUtil.getOriginY(
          _initialOriginY,
          capturedImage.width,
        );
        int newWidth = ImageUtil.getNewWidth(
          _initialWidth,
          capturedImage.height,
        );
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
        img.Image croppedImage = img.copyCrop(
          capturedImage,
          x: originX,
          y: originY,
          width: newWidth,
          height: newHeight,
        );

        // Convert the cropped image back to bytes
        final croppedBytes = img.encodeJpg(croppedImage);

        await croppedFile.writeAsBytes(croppedBytes);
      } else {
        _initialOriginX = 100;
        _initialOriginY = 600;
        _initialWidth = 950;
        _initialHeight = 650;

        int originX = ImageUtil.getOriginX(
          _initialOriginX,
          capturedImage.width,
          inverted: false,
        );
        int originY = ImageUtil.getOriginY(
          _initialOriginY,
          capturedImage.height,
          inverted: false,
        );
        int newWidth = ImageUtil.getNewWidth(
          _initialWidth,
          capturedImage.width,
          inverted: false,
        );
        int newHeight = ImageUtil.getNewHeight(
          _initialHeight,
          capturedImage.height,
          inverted: false,
        );

        if (originX + newWidth > capturedImage.width) {
          newWidth = capturedImage.width - originX;
        }

        if (originY + newHeight > capturedImage.height) {
          newHeight = capturedImage.height - originY;
        }

        // Crop the image using the image package
        img.Image croppedImage = img.copyCrop(
          capturedImage,
          x: originX,
          y: originY,
          width: newWidth,
          height: newHeight,
        );

        // Convert the cropped image back to bytes
        final croppedBytes = img.encodeJpg(croppedImage);

        await croppedFile.writeAsBytes(croppedBytes);
      }

      // Assign cropped file to the appropriate controller property
      if (widget.imageType == AppConstants.REG_IMAGE_TYPE_NID_FRONT) {
        onboardController.nidFrontImageFile = croppedFile;
      } else if (widget.imageType == AppConstants.REG_IMAGE_TYPE_NID_BACK) {
        onboardController.nidBackImageFile = croppedFile;
      }

      onboardController.isCameraInProcess.value = false;
      Get.offNamed(
        RouteHelper.getCustomerRegImagePreviewRoute(widget.imageType),
      );
    });
  }

  void onBackPressed(CustomerOnboardingController controller) {
    if (AppConstants.REG_IMAGE_TYPE_NID_FRONT == widget.imageType) {
      // controller.resetData();
      // Get.close(2);
      Get.offNamed(RouteHelper.getDashboardRoute());
      // Get.offNamed(
      //   RouteHelper.getCustomerRegOtherInfoRoute(),
      // );
    } else if (AppConstants.REG_IMAGE_TYPE_NID_BACK == widget.imageType) {
      Get.offNamed(
        RouteHelper.getCustomerRegNidCameraRoute(
          AppConstants.REG_IMAGE_TYPE_NID_FRONT,
        ),
      );
    }
  }
}

class InvertedCircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      // ..addOval(new Rect.fromCircle(
      //     center: new Offset(size.width / 2, size.height / 2),
      //     radius: size.width * 0.45))
      ..addRect(
        Rect.fromLTWH(50, 250, size.width - 100, (size.width - 100) * 0.7),
      )
      ..addRect(Rect.fromLTWH(0.0, 0.0, size.width, size.height))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
