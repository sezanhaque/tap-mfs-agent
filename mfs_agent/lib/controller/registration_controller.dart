
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/registration_repo.dart';

class RegistrationController extends GetxController implements GetxService {
  final RegistrationRepo regRepo;

  RegistrationController({@required this.regRepo});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var mobileNumber = "".obs;
  var mobileNumberValidationError = "".obs;
  var shouldShowError = false.obs;

  var mno = "";

  var otpReferenceId = "";

  bool agreedToTerms = false;
  bool isExistingUser;

  var isCameraInProcess = false.obs;
  File nidFrontImageFile;
  File nidBackImageFile;
  File selfieImageFile;

  Future<ResponseModel> registerUserFirstStep(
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
  }

  String getUserMobileNumber() {
    return regRepo.getUserMobileNumber();
  }

  String getUserMno() {
    return regRepo.getUserMno();
  }

  void captureFromCamera(){

  }
}
