import 'package:agentapp/controller/utility_bill_controller.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/repository/utility_bill_repo.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Binding class for Utility Bill Module
class UtilityBillBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UtilityBillRepo>(() => UtilityBillRepo(
          apiClient: Get.find<ApiClient>(),
          sharedPreferences: Get.find<SharedPreferences>(),
        ));

    Get.lazyPut<UtilityBillController>(() => UtilityBillController(
          utilityBillRepo: Get.find<UtilityBillRepo>(),
          sharedPreferences: Get.find<SharedPreferences>(),
        ));
  }
}
