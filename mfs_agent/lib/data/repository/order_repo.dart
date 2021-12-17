import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/model/body/update_status_body.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get/state_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderRepo extends GetxService {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  OrderRepo({@required this.apiClient, @required this.sharedPreferences});

  Future<Response> getAllOrders() {
    return apiClient.getData(AppConstants.ALL_ORDERS_URI + getUserToken());
  }

  Future<Response> getCurrentOrders() {
    return apiClient.getData(AppConstants.CURRENT_ORDERS_URI + getUserToken());
  }

  Future<Response> getLatestOrders() {
    return apiClient.getData(AppConstants.LATEST_ORDERS_URI + getUserToken());
  }

  Future<Response> updateOrderStatus(UpdateStatusBody updateStatusBody) {
    updateStatusBody.token = getUserToken();
    return apiClient.postData(
        AppConstants.UPDATE_ORDER_STATUS_URI, updateStatusBody.toJson());
  }

  Future<Response> getOrderDetails(int orderID) {
    return apiClient.getData(
        '${AppConstants.ORDER_DETAILS_URI}${getUserToken()}&order_id=$orderID');
  }

  String getUserToken() {
    return sharedPreferences.getString(AppConstants.TOKEN) ?? "";
  }
}
