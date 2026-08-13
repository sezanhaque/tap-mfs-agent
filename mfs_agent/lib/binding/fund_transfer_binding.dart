import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controller/fund_transfer_controller.dart';
import '../data/api/api_client.dart';
import '../data/repository/fund_transfer_repo.dart';

/// Scopes the fund transfer flow to its entry route.
///
/// Previously the controller was registered globally with `fenix: true`, so it
/// could be torn down and silently recreated mid-flow with a null
/// `selectedBank`. Binding it to the entry route gives it one clear lifetime.
class FundTransferBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FundTransferRepo>(
      () => FundTransferRepoImpl(client: Get.find<ApiClient>()),
    );

    Get.lazyPut<FundTransferController>(
      () => FundTransferController(
        repo: Get.find<FundTransferRepo>(),
        sharedPreferences: Get.find<SharedPreferences>(),
      ),
    );
  }
}
