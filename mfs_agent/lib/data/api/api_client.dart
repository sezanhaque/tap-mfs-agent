import 'dart:async';

import 'package:agentapp/controller/network_controller.dart';
import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/data/model/response/error_response.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/foundation.dart' as Foundation;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient extends GetConnect implements GetxService {
  final String appBaseUrl;
  final SharedPreferences sharedPreferences;

  String token;
  Map<String, String> mainHeaders;

  ApiClient({@required this.appBaseUrl, @required this.sharedPreferences}) {
    baseUrl = appBaseUrl;
    timeout = Duration(seconds: 120);
    token = sharedPreferences.getString(AppConstants.TOKEN);
    print('Token: $token');
    mainHeaders = {
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token'
    };
    httpClient.addRequestModifier<void>((request) {
      // if (request.url.toString().contains('nidfeesSubmit')) {
      //   return request.copyWith(
      //       url: Uri.parse(
      //           'http://103.167.120.20:8080/api_middleware-0.0.1-SNAPSHOT/nid_payment'));
      // } else if (request.url.toString().contains('/tuitionPayment')) {
      //   var newRequest = request.copyWith(
      //       url: Uri.parse(
      //           'http://103.167.120.20:8080/api_middleware-0.0.1-SNAPSHOT/tuitionPayment'));
      //   return newRequest;
      // } else if (request.url.toString().contains('/insurancePayment')) {
      //   var newRequest = request.copyWith(
      //       url: Uri.parse(
      //           'http://103.167.120.20:8080/api_middleware-0.0.1-SNAPSHOT/insurancePayment'));
      //   return newRequest;
      // }

      var newRequest = request.copyWith(headers: {'deviceId': sharedPreferences.getString(AppConstants.DEVICE_ID)});
      return newRequest;
    });
    httpClient.addResponseModifier((request, response) {
      if (response.statusCode == 401) {
        UserStatusController controller = Get.find<UserStatusController>();
        controller.logout();
        showSnackBar(
            title: 'session_expired'.tr,
            message: 'session_expired_due_to_inactivity'.tr,
            type: SnackbarType.Warning.index);
      }
      return response;
    });
  }

  Future<Response> getData(
    String uri, {
    Map<String, dynamic> query,
    String contentType,
    Map<String, String> headers,
    Function(dynamic) decoder,
  }) async {
    try {
      Response response = await get(
        uri,
        contentType: contentType,
        query: query,
        headers: headers ?? mainHeaders,
        decoder: decoder,
      );
      response = handleResponse(response);
      if (Foundation.kDebugMode) {
        print('====> GetX Call: $uri\nToken: $token');
        print("====> Query $query");
        print("====> Header ${headers ?? mainHeaders}");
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
    Map<String, dynamic> query,
    String contentType,
    Map<String, String> headers,
    Function(dynamic) decoder,
    Function(double) uploadProgress,
  }) async {
    try {
      if (Foundation.kDebugMode) {
        print('====> GetX Call: $uri\nToken: $token');
        print('====> GetX Body: $body');
      }
      Response response = await post(
        uri,
        body,
        query: query,
        contentType: contentType,
        headers: headers ?? mainHeaders,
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
    Map<String, dynamic> query,
    String contentType,
    Map<String, String> headers,
    Function(dynamic) decoder,
    Function(double) uploadProgress,
  }) async {
    try {
      if (Foundation.kDebugMode) {
        print('====> GetX Call: $uri\nToken: $token');
        print('====> GetX Body: $body');
      }
      Response response = await put(
        uri,
        body,
        query: query,
        contentType: contentType,
        headers: headers ?? mainHeaders,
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
    Map<String, dynamic> query,
    String contentType,
    Map<String, String> headers,
    Function(dynamic) decoder,
  }) async {
    try {
      if (Foundation.kDebugMode) {
        print('====> GetX Call: $uri\nToken: $token');
      }
      Response response = await delete(
        uri,
        headers: headers ?? mainHeaders,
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
            statusText: _errorResponse.errors[0].message);
      } else if (_response.body.toString().startsWith('{message')) {
        _response = Response(
            statusCode: _response.statusCode,
            body: _response.body,
            statusText: _response.body['message']);
      }
    } else if (_response.hasError && _response.body == null) {
      Get.find<InternetController>().isOnline = false;
      Get.find<InternetController>().recheckInternet();
      _response = Response(
          statusCode: 0,
          statusText:
              'Connection to API server failed due to internet connection');
    }
    return _response;
  }
}
