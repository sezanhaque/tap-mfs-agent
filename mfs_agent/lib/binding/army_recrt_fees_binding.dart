import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controller/army_recrt_fees_controller.dart';
import '../data/api/api_client.dart';
import '../data/repository/army_recrt_fees_repo.dart';

class ArmyRecrtFeesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ArmyRecrtFeesRepo>(() => ArmyRecrtFeesRepo(
        apiClient: Get.find<ApiClient>(),
        sharedPreferences: Get.find<SharedPreferences>()));

    Get.lazyPut<ArmyRecrtFeesController>(() => ArmyRecrtFeesController(
        armyRecrtFeesRepo: Get.find<ArmyRecrtFeesRepo>()));
  }
}
