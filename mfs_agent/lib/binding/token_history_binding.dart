import 'package:agentapp/controller/token_history_controller.dart';
import 'package:agentapp/data/repository/token_history_repo.dart';
import 'package:get/get.dart';

/// Binding class for Utility Bill Module
class TokenHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() =>
        TokenHistoryRepo(sharedPreferences: Get.find(), apiClient: Get.find()));
    Get.lazyPut(() => TokenHistoryController(
        tokenHistoryRepo: Get.find(), sharedPreferences: Get.find()));
  }
}
