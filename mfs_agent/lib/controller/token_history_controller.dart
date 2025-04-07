import 'package:get/get.dart';

class TokenHistoryController extends GetxController {
  RxBool isLoading = false.obs;

  Map<String, dynamic> orgList = {};

  Map<String, dynamic> selectedOrg = {};


  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> fetchOrgList() async {
    // TODO: Implement fetchTokenHistoryList
  }

  Future<void> fetchTokenHistoryList() async {
    // TODO: Implement fetchTokenHistoryList
  }
}
