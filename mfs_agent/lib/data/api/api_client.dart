import 'dart:async';
import 'dart:io';

import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/presentation/connectivity/connectivity_gate_service.dart';
import 'package:agentapp/data/api/pinned_io_client.dart';
import 'package:agentapp/data/model/response/error_response.dart';
import 'package:agentapp/data/security/certificate_pin_verifier.dart';
import 'package:agentapp/data/security/risk_signals_client.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient extends GetConnect implements GetxService {
  final String appBaseUrl;
  final SharedPreferences sharedPreferences;

  /// Level 1 SSL pinning (Android): certificate verdicts via the native pin
  /// table, and the X-Risk-Signals header from the native RiskSignalStore.
  final CertificatePinVerifier _pinVerifier = CertificatePinVerifier();
  final RiskSignalsClient _riskSignals = RiskSignalsClient();
  GetHttpClient? _pinnedClient;

  /// GetConnect never passes a custom [IClient] to its internal client, so the
  /// only supported seam for certificate pinning is overriding this getter.
  /// Android gets the pinned transport; iOS/web keep the stock transport
  /// (pinning there is a separate track — this must stay a safe no-op).
  @override
  GetHttpClient get httpClient {
    if (kIsWeb || !Platform.isAndroid) return super.httpClient;
    return _pinnedClient ??= GetHttpClient(
      userAgent: userAgent,
      sendUserAgent: sendUserAgent,
      timeout: timeout,
      followRedirects: followRedirects,
      maxRedirects: maxRedirects,
      maxAuthRetries: maxAuthRetries,
      allowAutoSignedCert: allowAutoSignedCert,
      baseUrl: baseUrl,
      trustedCertificates: trustedCertificates,
      withCredentials: withCredentials,
      findProxy: findProxy,
      customClient: PinnedIoClient(_pinVerifier),
    );
  }

  @override
  void onClose() {
    _pinnedClient?.close();
    super.onClose();
  }

  ApiClient({required this.appBaseUrl, required this.sharedPreferences}) {
    baseUrl = appBaseUrl;
    timeout = Duration(seconds: 120);

    httpClient.addRequestModifier<void>((request) {
      String? token = sharedPreferences.getString(AppConstants.TOKEN);
      String? deviceId = sharedPreferences.getString(AppConstants.DEVICE_ID);
      String? msisdn = sharedPreferences.getString(
        AppConstants.USER_MOBILE_NUMBER,
      );

      // Add token, msisdn and device id to headers if available in shared preferences
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      if (msisdn != null) {
        request.headers['msisdn'] = msisdn;
      }
      if (deviceId != null) {
        request.headers['deviceId'] = deviceId;
      }

      // Add content type to headers if not already present
      if (!request.headers.containsKey('Content-Type')) {
        request.headers['Content-Type'] = 'application/json; charset=UTF-8';
      }
      request.headers['Api-Key'] = AppConstants.API_KEY;

      request.headers.remove(HttpHeaders.contentTypeHeader);

      // request.headers['Api-Key'] = AppConstants.API_KEY;
      // if (!request.headers.containsKey('Content-Type')) {
      //   request.headers['Content-Type'] = 'application/json; charset=UTF-8';
      // }
      print("Request header content type: ${request.headers['Content-Type']}");
      return request;
    });

    // Soft fraud-risk signals for backend scoring — same header name/format as
    // the Customer App's OkHttp interceptor (see native RiskSignalStore).
    httpClient.addRequestModifier<void>((request) async {
      final riskSignals = await _riskSignals.headerJson();
      if (riskSignals != null) {
        request.headers['X-Risk-Signals'] = riskSignals;
      }
      return request;
    });

    httpClient.addResponseModifier((request, Response response) {
      if (response.statusCode == 401) {
        UserStatusController controller = Get.find<UserStatusController>();
        controller.logout();
        showSnackBar(
          title: 'session_expired'.tr,
          message: 'session_expired_due_to_inactivity'.tr,
          type: SnackbarType.Warning.index,
          position: SnackPosition.TOP,
        );
      }
      if (response.statusCode == 406 || response.statusCode == 409) {
        // UserStatusController controller = Get.find<UserStatusController>();
        // controller.logout();
        // sharedPreferences.clear();
        sharedPreferences.remove(AppConstants.USER_MOBILE_NUMBER);
        sharedPreferences.remove(AppConstants.TOKEN);

        if (Get.currentRoute != RouteHelper.getUserMobileNumberInputRoute()) {
          Get.offAllNamed(RouteHelper.getUserMobileNumberInputRoute());
        }

        showSnackBar(
          message: getResponseMessage(response),
          type: SnackbarType.Failed.index,
          position: SnackPosition.TOP,
        );
      }
      return response;
    });
  }

  Future<Response> getData(
    String uri, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
  }) async {
    try {
      Response response = await get(
        uri,
        contentType: contentType,
        query: query,
        headers: headers,
        decoder: decoder,
      );
      response = handleResponse(response);
      if (kDebugMode) {
        print("====> Query $query");
        print("====> Header $headers");
        print(
          '====> GetX Response: [${response.statusCode}] $uri\n${response.body}',
        );
      }
      return response;
    } catch (e) {
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  Future<Response> postData(
    String uri,
    dynamic body, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
    Function(double)? uploadProgress,
  }) async {
    try {
      if (kDebugMode) {
        print('====> GetX Body: $body');
      }
      Response response = await post(
        uri,
        body,
        query: query,
        contentType: contentType,
        headers: headers,
        decoder: decoder,
        uploadProgress: uploadProgress,
      );
      response = handleResponse(response);
      if (kDebugMode) {
        print(
          '====> GetX Response: [${response.statusCode}] $uri\n${response.body}',
        );
      }
      return response;
    } catch (e) {
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  Future<Response> putData(
    String uri,
    dynamic body, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
    Function(double)? uploadProgress,
  }) async {
    try {
      if (kDebugMode) {
        print('====> GetX Body: $body');
      }
      Response response = await put(
        uri,
        body,
        query: query,
        contentType: contentType,
        headers: headers,
        decoder: decoder,
        uploadProgress: uploadProgress,
      );
      response = handleResponse(response);
      if (kDebugMode) {
        print(
          '====> GetX Response: [${response.statusCode}] $uri\n${response.body}',
        );
      }
      return response;
    } catch (e) {
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  Future<Response> deleteData(
    String uri, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
  }) async {
    try {
      if (kDebugMode) {}
      Response response = await delete(
        uri,
        headers: headers,
        contentType: contentType,
        query: query,
        decoder: decoder,
      );
      response = handleResponse(response);
      if (kDebugMode) {
        print(
          '====> GetX Response: [${response.statusCode}] $uri\n${response.body}',
        );
      }
      return response;
    } catch (e) {
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  Response handleResponse(Response response) {
    Response response0 = response;
    if (response0.hasError &&
        response0.body != null &&
        response0.body is! String) {
      if (response0.body.toString().startsWith('{errors: [{code:')) {
        ErrorResponse errorResponse = ErrorResponse.fromJson(response0.body);
        response0 = Response(
          statusCode: response0.statusCode,
          body: response0.body,
          statusText: errorResponse.errors![0].message,
        );
      } else if (response0.body.toString().startsWith('{message')) {
        response0 = Response(
          statusCode: response0.statusCode,
          body: response0.body,
          statusText: response0.body['message'],
        );
      }
    } else if (response0.hasError && response0.body == null) {
      // A null-body API error may mean the connection dropped — re-probe so the
      // no-internet gate surfaces if we are genuinely offline. Backend-down is
      // not "no internet", so this only triggers a probe; it never forces it.
      if (Get.isRegistered<ConnectivityGateService>()) {
        Get.find<ConnectivityGateService>().updateInternetConnection();
      }

      response0 = Response(statusCode: 0, statusText: 'Something went wrong.');
    }
    return response0;
  }
}
