import 'dart:io';

import 'package:agentapp/controller/auth_controller.dart';
import 'package:agentapp/controller/splash_controller.dart';
import 'package:agentapp/data/model/response/profile_model.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/util/styles.dart';
import 'package:agentapp/view/commonComponents/custom_button.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:agentapp/view/commonComponents/my_text_field.dart';
import 'package:agentapp/view/screens/profile/widget/profile_bg_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UpdateProfileScreen extends StatelessWidget {
  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  UpdateProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (Get.find<AuthController>().profileModel == null) {
      Get.find<AuthController>().getProfile();
    }
    Get.find<AuthController>().initData();

    return Scaffold(
      backgroundColor: Theme.of(context).cardColor,
      body: GetBuilder<AuthController>(
        builder: (authController) {
          if (authController.profileModel != null) {
            _firstNameController.text =
                authController.profileModel!.fName ?? '';
            _lastNameController.text = authController.profileModel!.lName ?? '';
            _phoneController.text = authController.profileModel!.phone ?? '';
            _emailController.text = authController.profileModel!.email ?? '';
          }

          return authController.profileModel != null
              ? ProfileBgWidget(
                  backButton: true,
                  circularImage: Center(
                    child: Stack(
                      children: [
                        ClipOval(
                          child: authController.pickedFile != null
                              ? GetPlatform.isWeb
                                    ? Image.network(
                                        authController.pickedFile!.path,
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.file(
                                        File(authController.pickedFile!.path),
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                      )
                              : FadeInImage.assetNetwork(
                                  placeholder: ImageConstants.placeholder,
                                  image:
                                      '${Get.find<SplashController>().configModel!.baseUrls!.deliveryManImageUrl}/${authController.profileModel!.image}',
                                  height: 80,
                                  width: 80,
                                  fit: BoxFit.cover,
                                  imageErrorBuilder: (c, o, s) => Image.asset(
                                    ImageConstants.placeholder,
                                    height: 80,
                                    width: 80,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: () => authController.pickImage(),
                            child: Container(
                              height: 15,
                              width: 15,
                              margin: EdgeInsets.all(
                                Dimensions.PADDING_SIZE_EXTRA_SMALL,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  width: 1,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              child: Icon(Icons.edit, size: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  mainWidget: Column(
                    children: [
                      Expanded(
                        child: Scrollbar(
                          child: SingleChildScrollView(
                            physics: BouncingScrollPhysics(),
                            padding: EdgeInsets.all(
                              Dimensions.PADDING_SIZE_SMALL,
                            ),
                            child: Center(
                              child: SizedBox(
                                width: 1170,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'first_name'.tr,
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                        color: Theme.of(context).disabledColor,
                                      ),
                                    ),
                                    SizedBox(
                                      height:
                                          Dimensions.PADDING_SIZE_EXTRA_SMALL,
                                    ),
                                    MyTextField(
                                      hintText: 'first_name'.tr,
                                      controller: _firstNameController,
                                      focusNode: _firstNameFocus,
                                      nextFocus: _lastNameFocus,
                                      inputType: TextInputType.name,
                                      capitalization: TextCapitalization.words,
                                    ),
                                    SizedBox(
                                      height: Dimensions.PADDING_SIZE_LARGE,
                                    ),
                                    Text(
                                      'last_name'.tr,
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                        color: Theme.of(context).disabledColor,
                                      ),
                                    ),
                                    SizedBox(
                                      height:
                                          Dimensions.PADDING_SIZE_EXTRA_SMALL,
                                    ),
                                    MyTextField(
                                      hintText: 'last_name'.tr,
                                      controller: _lastNameController,
                                      focusNode: _lastNameFocus,
                                      nextFocus: _emailFocus,
                                      inputType: TextInputType.name,
                                      capitalization: TextCapitalization.words,
                                    ),
                                    SizedBox(
                                      height: Dimensions.PADDING_SIZE_LARGE,
                                    ),
                                    Text(
                                      'email'.tr,
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                        color: Theme.of(context).disabledColor,
                                      ),
                                    ),
                                    SizedBox(
                                      height:
                                          Dimensions.PADDING_SIZE_EXTRA_SMALL,
                                    ),
                                    MyTextField(
                                      hintText: 'email'.tr,
                                      controller: _emailController,
                                      focusNode: _emailFocus,
                                      inputAction: TextInputAction.done,
                                      inputType: TextInputType.emailAddress,
                                    ),
                                    SizedBox(
                                      height: Dimensions.PADDING_SIZE_LARGE,
                                    ),
                                    Text(
                                      'phone'.tr,
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                        color: Theme.of(context).disabledColor,
                                      ),
                                    ),
                                    SizedBox(
                                      height:
                                          Dimensions.PADDING_SIZE_EXTRA_SMALL,
                                    ),
                                    MyTextField(
                                      hintText: 'phone'.tr,
                                      controller: _phoneController,
                                      focusNode: _phoneFocus,
                                      inputType: TextInputType.phone,
                                      isEnabled: false,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      !authController.isLoading
                          ? CustomButton(
                              onPressed: () => _updateProfile(authController),
                              margin: EdgeInsets.all(
                                Dimensions.PADDING_SIZE_SMALL,
                              ),
                              buttonText: 'update'.tr,
                            )
                          : Center(child: CircularProgressIndicator()),
                    ],
                  ),
                )
              : Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  void _updateProfile(AuthController authController) async {
    String firstName = _firstNameController.text.trim();
    String lastName = _lastNameController.text.trim();
    String email = _emailController.text.trim();
    String phoneNumber = _phoneController.text.trim();

    if (authController.profileModel!.fName == firstName &&
        authController.profileModel!.lName == lastName &&
        authController.profileModel!.phone == phoneNumber &&
        authController.profileModel!.email == _emailController.text &&
        authController.pickedFile == null) {
      showCustomSnackBar('change_something_to_update'.tr);
    } else if (firstName.isEmpty) {
      showCustomSnackBar('enter_your_first_name'.tr);
    } else if (lastName.isEmpty) {
      showCustomSnackBar('enter_your_last_name'.tr);
    } else if (email.isEmpty) {
      showCustomSnackBar('enter_email_address'.tr);
    } else if (!GetUtils.isEmail(email)) {
      showCustomSnackBar('enter_a_valid_email_address'.tr);
    } else if (phoneNumber.isEmpty) {
      showCustomSnackBar('enter_phone_number'.tr);
    } else if (phoneNumber.length < 6) {
      showCustomSnackBar('enter_a_valid_phone_number'.tr);
    } else {
      ProfileModel updatedUser = ProfileModel(
        fName: firstName,
        lName: lastName,
        email: email,
        phone: phoneNumber,
      );
      bool isSuccess = await authController.updateUserInfo(
        updatedUser,
        Get.find<AuthController>().getUserToken(),
      );
      if (isSuccess) {
        authController.getProfile();
      }
    }
  }
}
