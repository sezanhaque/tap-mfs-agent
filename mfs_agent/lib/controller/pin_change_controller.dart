import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/menu_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PinChangeController extends GetxController implements GetxService {
  final SharedPreferences sharedPreferences;
  final MenuRepo menuRepo;

  PinChangeController({
    @required this.sharedPreferences,
    @required this.menuRepo,
  });

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<ResponseModel> pinUpdate(currentPin, newPin) async {
    _isLoading = true;
    update();
    Response response = await menuRepo.pinUpdate(currentPin, newPin);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      responseModel =
          ResponseModel(true, response?.body["message"] ?? "Successful");
    } else if (response.statusCode == 400) {
      responseModel = ResponseModel(false, response?.body["message"]);
    } else {
      responseModel = ResponseModel(false, response?.statusText ?? "Failed!");
    }
    _isLoading = false;
    update();
    return responseModel;
  }
}
