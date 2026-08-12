import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/presentation/connectivity/connectivity_gate_service.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global session handling for API responses: 401 logs the user out, 406/409
/// clear the stored session and bounce back to the mobile-number screen.
///
/// Moved verbatim from `ApiClient`'s GetConnect response modifier when the
/// transport became Dio. Dio's default `validateStatus` means these statuses
/// arrive as errors, so [onError] is the live path; [onResponse] covers a request
/// that opted into a permissive `validateStatus`. Both funnel into
/// [_handleStatus], so the behaviour is identical either way.
///
/// A [dio.DioException] with no response is a genuine transport failure and
/// re-probes the connectivity gate — the same thing `handleResponse` used to do
/// for a null body.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class AuthResponseInterceptor extends dio.Interceptor {
  AuthResponseInterceptor({required this.sharedPreferences});

  final SharedPreferences sharedPreferences;

  @override
  void onResponse(
    dio.Response<dynamic> response,
    dio.ResponseInterceptorHandler handler,
  ) {
    _handleStatus(response.statusCode, response.data, response.statusMessage);
    handler.next(response);
  }

  @override
  void onError(dio.DioException err, dio.ErrorInterceptorHandler handler) {
    final dio.Response<dynamic>? response = err.response;
    if (response == null) {
      // No response at all — the connection may have dropped, so re-probe and
      // let the no-internet gate surface if we are genuinely offline.
      // Backend-down is not "no internet": this only triggers a probe.
      if (Get.isRegistered<ConnectivityGateService>()) {
        Get.find<ConnectivityGateService>().updateInternetConnection();
      }
    } else {
      _handleStatus(response.statusCode, response.data, response.statusMessage);
    }
    handler.next(err);
  }

  void _handleStatus(int? statusCode, dynamic body, String? statusMessage) {
    if (statusCode == 401) {
      if (Get.isRegistered<UserStatusController>()) {
        Get.find<UserStatusController>().logout();
      }
      showSnackBar(
        title: 'session_expired'.tr,
        message: 'session_expired_due_to_inactivity'.tr,
        type: SnackbarType.Warning.index,
        position: SnackPosition.TOP,
      );
      return;
    }

    if (statusCode == 406 || statusCode == 409) {
      sharedPreferences.remove(AppConstants.USER_MOBILE_NUMBER);
      sharedPreferences.remove(AppConstants.TOKEN);

      if (Get.currentRoute != RouteHelper.getUserMobileNumberInputRoute()) {
        Get.offAllNamed(RouteHelper.getUserMobileNumberInputRoute());
      }

      showSnackBar(
        // getResponseMessage() indexes body by key, so hand it a decoded map
        // only; a plain-string body falls back to its default message.
        message: getResponseMessage(
          Response<dynamic>(
            statusCode: statusCode,
            body: body is Map ? body : null,
            statusText: statusMessage,
          ),
        ),
        type: SnackbarType.Failed.index,
        position: SnackPosition.TOP,
      );
    }
  }
}
