import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/controller/localization_controller.dart';
import 'package:mfs_agent/controller/splash_controller.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/util/app_constants.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/util/styles.dart';
import 'package:mfs_agent/view/commonComponents/custom_button.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';
import 'package:mfs_agent/view/screens/language/widget/language_widget.dart';

class LanguageScreen extends StatelessWidget {
  final bool fromSettings;

  LanguageScreen({@required this.fromSettings});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GetBuilder<LocalizationController>(
            builder: (localizationController) {
          return Column(children: [
            Expanded(
                child: Center(
              child: Scrollbar(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  padding: EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
                  child: Center(
                      child: SizedBox(
                    width: 1170,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Image.asset(ImageConstants.logo_tap, width: 75),
                      SizedBox(height: Dimensions.PADDING_SIZE_SMALL),
                      Text(AppConstants.APP_NAME,
                          style: robotoMedium.copyWith(
                              fontSize: Dimensions.FONT_SIZE_LARGE)),
                      SizedBox(height: 30),
                      Align(
                          alignment: Alignment.centerLeft,
                          child:
                              Text('select_language'.tr, style: robotoRegular)),
                      SizedBox(height: Dimensions.PADDING_SIZE_EXTRA_SMALL),
                      GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: (1 / 1),
                        ),
                        itemCount: AppConstants.languages.length,
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemBuilder: (context, index) => LanguageWidget(
                          languageModel: AppConstants.languages[index],
                          localizationController: localizationController,
                          index: index,
                        ),
                      ),
                      SizedBox(height: Dimensions.PADDING_SIZE_LARGE),
                      Text('you_can_change_language'.tr,
                          style: robotoRegular.copyWith(
                            fontSize: Dimensions.FONT_SIZE_SMALL,
                            color: Theme.of(context).disabledColor,
                          )),
                    ]),
                  )),
                ),
              ),
            )),
            CustomButton(
              buttonText: 'save'.tr,
              margin: EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
              onPressed: () {
                if (AppConstants.languages.length > 0 &&
                    localizationController.selectedIndex != -1) {
                  localizationController.setLanguage(Locale(
                    AppConstants.languages[localizationController.selectedIndex]
                        .languageCode,
                    AppConstants.languages[localizationController.selectedIndex]
                        .countryCode,
                  ));
                  if (fromSettings) {
                    Navigator.pop(context);
                  } else {
                    Get.find<SplashController>().setIntro(false);
                    Get.offNamed(RouteHelper.getSignInRoute(""));
                  }
                } else {
                  showCustomSnackBar('select_a_language'.tr);
                }
              },
            ),
          ]);
        }),
      ),
    );
  }
}
