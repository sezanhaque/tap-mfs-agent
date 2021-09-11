import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/home_repo.dart';

class HomeController extends GetxController implements GetxService {
  final HomeRepo homeRepo;

  HomeController({@required this.homeRepo});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var availableBalance = "".obs;
  var showBalance = false.obs;

  Future<ResponseModel> checkBalance() async {
    _isLoading = true;
    update();
    Response response = await homeRepo.balanceCheck();
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      availableBalance.value = response.body["currentBalance"];

      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  String getUserPhoneNumber() {
    return homeRepo.getUserMobile();
  }
}
