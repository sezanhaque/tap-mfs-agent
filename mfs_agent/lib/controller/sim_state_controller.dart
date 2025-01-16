import 'package:agentapp/controller/sign_in_controller.dart';
import 'package:agentapp/services/sim_state_service.dart';
import 'package:get/get.dart';

class SimStateController extends GetxController {
  RxBool hasSim = true.obs;

  var simState = <Map<String, String>>[].obs;
  var isDialogShown = false.obs;

  @override
  void onInit() {
    super.onInit();

    // Listen for SIM state changes
    SimStateService.listenSimStateChanges((simState) {
      _handleSimState(simState);
    });

    // Check initial SIM state
    _checkInitialSimState();
  }

  Future<void> _checkInitialSimState() async {
    final simState = await SimStateService.getSimStates();
    _handleSimState(simState);
  }

  void _handleSimState(Map<String, dynamic> simState) {
    hasSim.value = simState["hasSim"] ?? false;

    if (!hasSim.value && !isDialogShown.value) {
      Get.find<SignInController>().unBindUser();
      isDialogShown.value = true;
    } else if (hasSim.value && isDialogShown.value) {
      Get.back();
      isDialogShown.value = false;
    }
  }
}
