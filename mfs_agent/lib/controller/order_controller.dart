import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/api/api_checker.dart';
import 'package:mfs_agent/data/model/body/update_status_body.dart';
import 'package:mfs_agent/data/model/response/order_details_model.dart';
import 'package:mfs_agent/data/model/response/order_model.dart';
import 'package:mfs_agent/data/repository/order_repo.dart';
import 'package:mfs_agent/view/commonComponents/custom_snackbar.dart';

class OrderController extends GetxController implements GetxService {
  final OrderRepo orderRepo;
  OrderController({@required this.orderRepo});

  List<OrderModel> _allOrderList;
  List<OrderModel> _currentOrderList;
  List<OrderModel> _latestOrderList;
  List<OrderDetailsModel> _orderDetailsModel;
  bool _isLoading = false;

  List<OrderModel> get allOrderList => _allOrderList;
  List<OrderModel> get currentOrderList => _currentOrderList;
  List<OrderModel> get latestOrderList => _latestOrderList;
  List<OrderDetailsModel> get orderDetailsModel => _orderDetailsModel;
  bool get isLoading => _isLoading;

  Future<void> getAllOrders() async {
    Response response = await orderRepo.getAllOrders();
    if (response.statusCode == 200) {
      _allOrderList = [];
      response.body
          .forEach((order) => _allOrderList.add(OrderModel.fromJson(order)));
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<void> getCurrentOrders() async {
    Response response = await orderRepo.getCurrentOrders();
    if (response.statusCode == 200) {
      _currentOrderList = [];
      response.body.forEach(
          (order) => _currentOrderList.add(OrderModel.fromJson(order)));
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<void> getLatestOrders() async {
    Response response = await orderRepo.getLatestOrders();
    if (response.statusCode == 200) {
      _latestOrderList = [];
      response.body
          .forEach((order) => _latestOrderList.add(OrderModel.fromJson(order)));
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<void> updateOrderStatus(int index, String status) async {
    _isLoading = true;
    update();
    UpdateStatusBody _updateStatusBody =
        UpdateStatusBody(orderId: _currentOrderList[index].id, status: status);
    Response response = await orderRepo.updateOrderStatus(_updateStatusBody);
    Get.back();
    if (response.statusCode == 200) {
      _currentOrderList[index].orderStatus = status;
      showCustomSnackBar(response.body['message'], isError: false);
    } else {
      ApiChecker.checkApi(response);
    }
    _isLoading = false;
    update();
  }

  Future<void> getOrderDetails(int orderID) async {
    _orderDetailsModel = null;
    Response response = await orderRepo.getOrderDetails(orderID);
    if (response.statusCode == 200) {
      _orderDetailsModel = [];
      response.body.forEach((orderDetails) =>
          _orderDetailsModel.add(OrderDetailsModel.fromJson(orderDetails)));
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }
}
