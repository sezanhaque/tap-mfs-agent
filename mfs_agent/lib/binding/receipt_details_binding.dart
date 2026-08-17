import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controller/receipt_details_controller.dart';
import '../data/api/api_client.dart';
import '../data/api/services/receipt_details_api_service.dart';
import '../data/repository/receipt_details_repo.dart';

/// Scopes the receipt details screen to its route.
///
/// Previously these were registered from inside `ReceiptDetailsScreen.build`,
/// which re-ran DI on every rebuild. Binding them to the route gives them one
/// clear lifetime, matching the rest of the app.
class ReceiptDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReceiptDetailsRepo>(
      () => ReceiptDetailsRepo(
        apiClient: Get.find<ApiClient>(),
        receiptDetailsApiService: Get.find<ReceiptDetailsApiService>(),
        sharedPreferences: Get.find<SharedPreferences>(),
      ),
    );

    Get.lazyPut<ReceiptDetailsController>(
      () => ReceiptDetailsController(
        receiptDetailsRepo: Get.find<ReceiptDetailsRepo>(),
        sharedPreferences: Get.find<SharedPreferences>(),
      ),
    );
  }
}
