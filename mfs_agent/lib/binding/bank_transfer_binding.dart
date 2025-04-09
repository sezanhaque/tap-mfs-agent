import 'package:agentapp/controller/bank_transfer_controller.dart';
import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/repository/bank_transfer_repo.dart';
import 'package:get/instance_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BankTransferBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BankTransferRepo>(() => BankTransferRepo(
          apiClient: Get.find<ApiClient>(),
          sharedPreferences: Get.find<SharedPreferences>(),
        ));
    Get.lazyPut<BankTransferController>(() => BankTransferController(
          bankTransferRepo: Get.find<BankTransferRepo>(),
        ));
  }
}
