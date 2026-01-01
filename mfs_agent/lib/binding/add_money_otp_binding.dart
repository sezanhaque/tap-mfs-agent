import 'package:get/get.dart';
import 'package:agentapp/controller/otp_controller.dart';

class AddMoneyOtpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OtpController>(() => OtpController());
  }
}
