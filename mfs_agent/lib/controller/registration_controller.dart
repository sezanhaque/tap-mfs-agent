import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:mfs_agent/data/api/api_checker.dart';
import 'package:mfs_agent/data/repository/registration_repo.dart';
import 'package:mfs_agent/models/nid_info_model.dart';
import 'package:mfs_agent/models/reg_other_info_model.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';

class RegistrationController extends GetxController implements GetxService {
  final RegistrationRepo regRepo;
  List<CameraDescription> cameras;

  RegistrationController({@required this.regRepo});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var mobileNumber = "".obs;
  var mobileNumberValidationError = "".obs;
  var shouldShowError = false.obs;

  var pin = "".obs;
  var obscurePin = true.obs;

  var mno = "";

  var otpReferenceId = "";

  bool agreedToTerms = false;
  bool isExistingUser;

  var isCameraInProcess = false.obs;
  File nidFrontImageFile;
  File nidBackImageFile;
  File selfieImageFile;
  File tradeLicenseImageFile;
  File tinImageFile;
  File shopImageFile;

  var isTlSelectedFromGallery = false.obs;
  var isTlSelectedFromCamera = false.obs;
  var isTinSelectedFromGallery = false.obs;
  var isTinSelectedFromCamera = false.obs;
  var isShopSelectedFromGallery = false.obs;
  var isShopSelectedFromCamera = false.obs;

  NidInfoModel nidInfoModel;
  RegOtherInfo regOtherInfo = new RegOtherInfo();

  /*Future<ResponseModel> registerUserFirstStep(
    String mobileNumber,
    String pin,
    String firstName,
    String lastName,
    String gender,
    String accountType,
    String occupation,
    String mno,
  ) async {
    _isLoading = true;
    update();
    Response response = await regRepo.registerUser(
      mobileNumber,
      pin,
      firstName,
      lastName,
      gender,
      accountType,
      occupation,
      mno,
    );
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    _isLoading = false;
    update();
    return responseModel;
  }*/

  String getUserMobileNumber() {
    return regRepo.getUserMobileNumber();
  }

  String getUserMno() {
    return regRepo.getUserMno();
  }

  String getUserToken() {
    return regRepo.getUserToken();
  }

  Future<bool> uploadNidPhotos() async {
    _isLoading = true;
    update();

    http.StreamedResponse response = await regRepo.uploadNidPhotos(
      nidFrontImageFile,
      nidBackImageFile,
      getUserMobileNumber(),
    );

    _isLoading = false;

    bool _isSuccess;

    Map map = jsonDecode(await response.stream.bytesToString());
    print("nid response after decode => " + map.toString());

    if (response.statusCode == 200) {
      try {
        nidInfoModel = NidInfoModel.fromJson(map["data"]);
      } catch (e) {
        print(e);
      }
      String message = map["message"];
      showCustomSnackBar(message, isError: false);
      _isSuccess = true;
    } else {
      ApiChecker.checkApi(Response(
          statusCode: response.statusCode,
          statusText: '${response.statusCode} ${response.reasonPhrase}'));
      showCustomSnackBar(response.reasonPhrase, isError: true);
      _isSuccess = false;
    }
    update();
    return _isSuccess;
  }

  Future<bool> uploadData() async {
    _isLoading = true;
    update();

    http.StreamedResponse response = await regRepo.uploadData(
      nidInfoModel,
      tradeLicenseImageFile,
      tinImageFile,
      shopImageFile,
      selfieImageFile,
      "Male",
      getUserToken(),
      getUserMobileNumber(),
      pin.value,
      getUserMno(),
      "Nominee",
      "Relation",
      regOtherInfo,
    );

    _isLoading = false;

    bool _isSuccess;
    Map map = jsonDecode(await response.stream.bytesToString());
    print("document response after decode => " + map.toString());

    if (response.statusCode == 200) {
      try {
        String message = map["message"];
        showCustomSnackBar(message, isError: false);
      } catch (e) {
        print(e);
      }
      _isSuccess = true;
    } else {
      ApiChecker.checkApi(
        Response(
          statusCode: response.statusCode,
          statusText: '${response.statusCode} ${response.reasonPhrase}',
        ),
      );
      showCustomSnackBar(response.reasonPhrase, isError: true);
      _isSuccess = false;
    }
    update();
    return _isSuccess;
  }

  List<DropdownMenuItem<String>> getShopTypes() {
    return regRepo.getShopTypes();
  }

  List<DropdownMenuItem<String>> getDivisionList() {
    return regRepo.getDivisionList();
  }

  List<DropdownMenuItem<String>> getDistrictList() {
    return regRepo.getDistrictList();
  }

  List<DropdownMenuItem<String>> getUpazillaList() {
    return regRepo.getUpazillaList();
  }

  List<DropdownMenuItem<String>> getUnionList() {
    return regRepo.getUnionList();
  }

  bool isPinValid() {
    return pin.value != null && pin.value.length == 4;
  }

  void setRegDone(bool isRegDone) {
    regRepo.setRegDone(isRegDone);
  }

  bool isOtherInfoValid() {
    if (regOtherInfo == null) {
      showCustomSnackBar('something_went_wrong'.tr, isError: true);
      return false;
    }

    return isShopNameValid() &&
        isShopTypeValid() &&
        isShopAddressValid() &&
        isDivisionValid() &&
        isDistrictValid() &&
        isUpazilaValid() &&
        isUnionValid() &&
        isContactNumberValid() &&
        isTradeLicenceValid() &&
        isEmailValid();
  }

  bool isShopNameValid() {
    if (regOtherInfo.shopName.isBlank) {
      showCustomSnackBar('shop_name_error'.tr, isError: true);
      return false;
    }
    return true;
  }

  bool isShopTypeValid() {
    if (regOtherInfo.shopType.isBlank) {
      showCustomSnackBar('shop_type_error'.tr, isError: true);
      return false;
    }
    return true;
  }

  bool isShopAddressValid() {
    if (regOtherInfo.shopAddress.isBlank) {
      showCustomSnackBar('shop_address_error'.tr, isError: true);
      return false;
    }
    return true;
  }

  bool isDivisionValid() {
    if (regOtherInfo.division.isBlank) {
      showCustomSnackBar('division_selection_error'.tr, isError: true);
      return false;
    }
    return true;
  }

  bool isDistrictValid() {
    if (regOtherInfo.district.isBlank) {
      showCustomSnackBar('district_selection_error'.tr, isError: true);
      return false;
    }
    return true;
  }

  bool isUpazilaValid() {
    if (regOtherInfo.upazilla.isBlank) {
      showCustomSnackBar('upazilla_selection_error'.tr, isError: true);
      return false;
    }
    return true;
  }

  bool isUnionValid() {
    if (regOtherInfo.unionName.isBlank) {
      showCustomSnackBar('union_selection_error'.tr, isError: true);
      return false;
    }
    return true;
  }

  bool isContactNumberValid() {
    if (regOtherInfo.contactNumber.isBlank ||
        regOtherInfo.contactNumber.length != 11) {
      showCustomSnackBar('contact_number_error'.tr, isError: true);
      return false;
    }
    return true;
  }

  bool isTradeLicenceValid() {
    if (regOtherInfo.tradeLicenceNumber.isBlank) {
      showCustomSnackBar('trade_licence_number_error'.tr, isError: true);
      return false;
    }
    return true;
  }

  bool isEmailValid() {
    if (regOtherInfo.contactNumber.isBlank)
      return true;
    else {
      if (regOtherInfo.email.isEmail)
        return true;
      else {
        showCustomSnackBar('invalid_email_error'.tr, isError: true);
        return false;
      }
    }
  }
}
