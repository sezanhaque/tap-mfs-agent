import 'package:agentapp/data/model/response/response_model.dart';
import 'package:agentapp/data/repository/home_repo.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/models/card_grid_item.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/screens/transactions/trns_helper.dart';
import 'package:get/get.dart';

class HomeController extends GetxController implements GetxService {
  final HomeRepo homeRepo;

  HomeController({required this.homeRepo});

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  var availableBalance = "".obs;
  var showBalance = false.obs;

  List<CardGridItem> get cardGridItems => [
    CardGridItem(
      title: 'customer_registration',
      color: GridColor1,
      imagePath: ImageConstants.customer_reg,
      onTap: () {
        Get.toNamed(RouteHelper.getCustomerRegMobileNumberRoute());
      },
    ),
    CardGridItem(
      title: 'cash_in',
      color: GridColor2,
      imagePath: ImageConstants.cashin,
      onTap: () {
        Get.toNamed(RouteHelper.getTrnsInfoInputScreen(TrnsType.CashIn.index));
      },
    ),
    CardGridItem(
      title: 'b2b',
      color: GridColor3,
      imagePath: ImageConstants.b2b,
      onTap: () {
        Get.toNamed(RouteHelper.getB2bTypesScreen());
      },
    ),
    CardGridItem(
      title: 'bill_pay',
      color: GridColor4,
      imagePath: ImageConstants.bill_pay,
      onTap: () {
        Get.toNamed(RouteHelper.getBillpayMainScreenRoute());
      },
    ),
    CardGridItem(
      title: 'fees',
      color: GridColor4,
      imagePath: ImageConstants.bill_pay,
      onTap: () {
        Get.toNamed(RouteHelper.getFeesMainScreenRoute());
      },
    ),
    CardGridItem(
      title: 'b2b_collection',
      color: GridColor2,
      imagePath: ImageConstants.merchant_payment,
      onTap: () {
        Get.toNamed(
          RouteHelper.getTrnsInfoInputScreen(TrnsType.MerchantPayment.index),
        );
      },
    ),

    CardGridItem(
      title: 'add_money'.tr,
      color: GridColor3,
      imagePath: ImageConstants.add_money,
      onTap: () {
        Get.toNamed(RouteHelper.getAddMoneyScreen());
      },
    ),
    CardGridItem(
      title: 'fund_transfer',
      color: GridColor1,
      imagePath: ImageConstants.ic_fund_transfer,
      onTap: () => Get.toNamed(RouteHelper.getFundTransferScreenRoute()),
    ),
  ];

  Future<ResponseModel> checkBalance() async {
    _isLoading = true;
    update();
    Response response = await homeRepo.balanceCheck();
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      availableBalance.value = response.body["currentBalance"];

      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<void> viewBalance() async {
    if (!showBalance.value) {
      Response response = await homeRepo.balanceCheck();
      if (response.statusCode == 200) {
        availableBalance.value = response.body["currentBalance"];
        showBalance.value = !showBalance.value;
        Future.delayed(const Duration(milliseconds: 5000), () {
          showBalance.value = !showBalance.value;
        });
      }
      // else {
      //   showBalance.value = false;
      //   showSnackBar(
      //       title: "no_internet".tr,
      //       message: "no_internet_message".tr,
      //       type: SnackbarType.Warning.index,
      //       position: SnackPosition.TOP);
      // }
    }
  }

  String getUserPhoneNumber() {
    return homeRepo.getUserMobile();
  }

  String getUserName() {
    return homeRepo.getUserName();
  }
}
