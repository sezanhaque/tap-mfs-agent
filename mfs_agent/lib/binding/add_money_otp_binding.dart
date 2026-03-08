import 'package:get/get.dart';

import '../controller/add_money_otp_controller.dart';

class AddMoneyOtpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddMoneyOtpController>(
      () => AddMoneyOtpController(),
      fenix: true,
    );
  }
}
