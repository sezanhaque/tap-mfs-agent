import 'dart:async';
import 'dart:io';

import 'package:agentapp/controller/network_service_controller.dart';
import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/data/model/response/error_response.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/foundation.dart' as Foundation;
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient extends GetConnect implements GetxService {
  final String appBaseUrl;
  final SharedPreferences sharedPreferences;

  ApiClient({required this.appBaseUrl, required this.sharedPreferences}) {
    baseUrl = appBaseUrl;
    timeout = Duration(seconds: 120);

    httpClient.addRequestModifier<void>((request) {
      String? token = sharedPreferences.getString(AppConstants.TOKEN);
      String? deviceId = sharedPreferences.getString(AppConstants.DEVICE_ID);
      String? msisdn =
          sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);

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
      if (Foundation.kDebugMode) {
        print("====> Query $query");
        print("====> Header ${headers}");
        print(
            '====> GetX Response: [${response.statusCode}] $uri\n${response.body}');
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
      if (Foundation.kDebugMode) {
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
      if (Foundation.kDebugMode) {
        print(
            '====> GetX Response: [${response.statusCode}] $uri\n${response.body}');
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
      if (Foundation.kDebugMode) {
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
      if (Foundation.kDebugMode) {
        print(
            '====> GetX Response: [${response.statusCode}] $uri\n${response.body}');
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
      if (Foundation.kDebugMode) {}
      Response response = await delete(
        uri,
        headers: headers,
        contentType: contentType,
        query: query,
        decoder: decoder,
      );
      response = handleResponse(response);
      if (Foundation.kDebugMode) {
        print(
            '====> GetX Response: [${response.statusCode}] $uri\n${response.body}');
      }
      return response;
    } catch (e) {
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  Response handleResponse(Response response) {
    Response _response = response;
    if (_response.hasError &&
        _response.body != null &&
        _response.body is! String) {
      if (_response.body.toString().startsWith('{errors: [{code:')) {
        ErrorResponse _errorResponse = ErrorResponse.fromJson(_response.body);
        _response = Response(
            statusCode: _response.statusCode,
            body: _response.body,
            statusText: _errorResponse.errors![0].message);
      } else if (_response.body.toString().startsWith('{message')) {
        _response = Response(
            statusCode: _response.statusCode,
            body: _response.body,
            statusText: _response.body['message']);
      }
    } else if (_response.hasError && _response.body == null) {
      // Get.find<InternetController>().isOnline = false;
      // Get.find<InternetController>().recheckInternet();

      Get.find<NetworkServiceController>().updateInternetConnection();

      _response = Response(
          statusCode: 0,
          statusText:
              'Connection to API server failed due to internet connection');
    }
    return _response;
  }
}
