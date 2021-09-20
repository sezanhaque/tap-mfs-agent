import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:mfs_agent/controller/registration_controller.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/size_config.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/view/commonComponents/custom_icon_button.dart';

class RegDocumentCameraPreviewScreen extends StatefulWidget {
  RegDocumentCameraPreviewScreen({
    Key key,
    this.imageType,
  }) : super(key: key);

  final String imageType;

  @override
  _RegDocumentCameraPreviewScreenState createState() =>
      _RegDocumentCameraPreviewScreenState();
}

class _RegDocumentCameraPreviewScreenState
    extends State<RegDocumentCameraPreviewScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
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
                    child: widget.imageType ==
                            AppConstants.REG_IMAGE_TYPE_TRADE_LICENSE
                        ? Image.file(regController.tradeLicenseImageFile)
                        : Image.file(regController.tinImageFile)),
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
                            SizedBox(
                              height: (SizeConfig.screenWidth - 160) +
                                  (SizeConfig.screenWidth - 160) * 0.8,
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton(
                              child: Text(
                                'retake'.tr,
                                style: TextStyle(
                                  fontSize: 14.0,
                                  color: Colors.redAccent,
                                ),
                              ),
                              onPressed: () {
                                Get.back();
                              },
                            ),
                            SizedBox(
                              width: 20,
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                primary: Colors.white,
                                backgroundColor: PrimaryColor,
                                onSurface: Colors.grey,
                              ),
                              child: Text(
                                'save'.tr,
                                style: TextStyle(
                                  fontSize: 14.0,
                                  color: Colors.white,
                                ),
                              ),
                              onPressed: () {
                                Get.back();
                                Get.back();
                              },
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
}

class InvertedCircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return new Path()
      // ..addOval(new Rect.fromCircle(
      //     center: new Offset(size.width / 2, size.height / 2),
      //     radius: size.width * 0.45))
      ..addRect(new Rect.fromLTWH(80, 150, size.width - 160,
          (size.width - 160) + (size.width - 160) * .7))
      ..addRect(new Rect.fromLTWH(0.0, 0.0, size.width, size.height))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
