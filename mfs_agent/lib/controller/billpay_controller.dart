import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/nid_service_model.dart';
import 'package:mfs_agent/data/model/response/response_model.dart';
import 'package:mfs_agent/data/repository/billspay_repo.dart';
import 'package:mfs_agent/data/repository/home_repo.dart';
import 'package:mfs_agent/helper/colors_utils.dart';
import 'package:mfs_agent/helper/route_helper.dart';
import 'package:mfs_agent/helper/ui_utils.dart';
import 'package:mfs_agent/util/dimensions.dart';
import 'package:mfs_agent/util/image_constants.dart';
import 'package:mfs_agent/view/commonComponents/card.dart';
import 'package:mfs_agent/view/commonComponents/custom_dialog.dart';
import 'package:mfs_agent/view/commonComponents/info_cell.dart';

enum BillType { NIDFees, running, stopped, paused }
enum BillUserType { Self, Other }

class BillPayController extends GetxController implements GetxService {
  final BillPayRepo billPayRepo;

  @override
  void onInit() {
    print('HomePageController initialized $_billType');
  }

  BillPayController({@required this.billPayRepo, @required this.homeRepo});

  final formKey = GlobalKey<FormBuilderState>();
  List<NidServiceModel> _nidServices;
  bool _isLoading = false;
  bool pinValid = false;
  String ErrorMessage = "";
  int selectedBillUserType = BillUserType.Self.index;
  FocusNode f1 = FocusNode();
  double chargeAmount = 0;
  double walletBanance = 0;
  final HomeRepo homeRepo;

  String userPinInput;
  int _billType;
  NidServiceModel selectedCorrectionType;
  TextEditingController notificationTextController =
      new TextEditingController(text: "01727262490");
  TextEditingController ammountTextController =
      new TextEditingController(text: "");
  TextEditingController nidNumberTextController =
      new TextEditingController(text: "");

  bool get isLoading => _isLoading;

  List<NidServiceModel> get getNidServices => _nidServices;
  bool checkFieldHasError(formControlName) {
    if (formKey.currentState != null &&
        formKey.currentState.fields != null &&
        formKey.currentState.fields.containsKey(formControlName)) {
      return formKey?.currentState?.fields[formControlName]?.hasError;
    }
    print('here');
    return false;
  }

  Future<ResponseModel> checkBalanceAndFetchCharges() async {
    update();
    _isLoading = true;
    List<Response> responses = await Future.wait([
      homeRepo.balanceCheck(),
      billPayRepo.getPaymentChange(
          transactionType: "NID",
          toUserNumber: notificationTextController.text,
          amount: double.parse(ammountTextController.text))
    ]);
    if (responses.any((element) => element.statusCode != 200)) {
      ErrorMessage = 'Something Went Wrong.';
    } else {
      walletBanance = responses[0].body["currentBalance"];
      chargeAmount = responses[1].body["chargeAmount"];
    }
    _isLoading = false;
    update();
  }

  void _fetchNidServices() async {
    _isLoading = true;
    update();
    Response response = await billPayRepo.getNidServicesList();
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      _nidServices = List<NidServiceModel>.from(
          response.body.map((e) => NidServiceModel.fromJson(e)).toList());
    } else {
      ErrorMessage = 'Something went wrong.';
    }

    _isLoading = false;
    update();
  }

  setBillType(int type) {
    _billType = type;
    if (_billType == BillType.NIDFees.index) _fetchNidServices();
  }

  void updateSelectedBillUserType(value) {
    selectedBillUserType = value;
    if (selectedBillUserType == BillUserType.Self.index) {
      notificationTextController.text = "01727262490";
    } else {
      notificationTextController.text = "";
      f1.requestFocus();
    }
    update();

    print(formKey.currentState.fields);
    // if (selectedBillUserType == BillUserType.Other.index)
    //   formKey.currentState.fields['notificationNumber'].requestFocus();
  }

  void updateCorrectionType(int value) {
    selectedCorrectionType =
        _nidServices.firstWhere((element) => element.id == value);
  }

  void nidFeesPayment() async {
    _isLoading = true;
    getProcessingDialog();
    update();
    Response response = await billPayRepo.nidFeePayment(
        nidNo: nidNumberTextController.text,
        correctionType: selectedCorrectionType.description,
        notificationNumber: notificationTextController.text,
        pin: userPinInput);
    ResponseModel responseModel;
    Get.back();
    if (response.statusCode == 200) {
      getSuccessDialog();
    } else {
      getErrorDialog();
      ErrorMessage = 'Something went wrong.';
    }

    _isLoading = false;

    update();
  }

  void getProcessingDialog() {
    Get.dialog(AppDialog(
      child: Container(
        child: LayoutBuilder(
          builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
              Container(
            height: lcontext.height - 117,
            child: (Column(
              children: [
                Container(
                  height: 83,
                  width: 83,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      // shape: BoxShape.circle,
                      borderRadius: BorderRadius.all(Radius.circular(100)),
                      border: Border.all(width: 4, color: PrimaryColor)),
                  child: Icon(
                    Icons.done,
                    color: PrimaryColor,
                    size: 48,
                  ),
                ),
                SpaceVerticalMedium(),
                Text("processing!"),
                SpaceVerticalMedium(),
              ],
            )),
          ),
        ),
      ),
    ));
  }

  void getSuccessDialog() {
    Get.dialog(WillPopScope(
      onWillPop: () => Get.offAll(RouteHelper.getDashboardRoute()),
      child: AppDialog(
        onClose: () => Get.offAll(RouteHelper.getDashboardRoute()),
        child: Container(
          child: LayoutBuilder(
            builder: (BuildContext lcontext, BoxConstraints lconstraints) =>
                Container(
              height: lcontext.height - 117,
              child: (Column(
                children: [
                  Container(
                    height: 83,
                    width: 83,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        // shape: BoxShape.circle,
                        borderRadius: BorderRadius.all(Radius.circular(100)),
                        border: Border.all(width: 4, color: PrimaryColor)),
                    child: Icon(
                      Icons.done,
                      color: PrimaryColor,
                      size: 48,
                    ),
                  ),
                  SpaceVerticalMedium(),
                  Text("অভিনন্দন!"),
                  SpaceVerticalMedium(),
                  Text(
                      "৳ ${ammountTextController.text} টাকার NID Service সংক্রান্ত বিল সফলভাবে গৃহীত হয়েছে"),
                  SpaceVerticalMedium(),
                  CardWrap(
                    cardWidth: double.maxFinite,
                    color: COLOR_INPUT_TEXT_BACKGROUND,
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "NID Fees:",
                            style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_SMALL,
                                color: PrimaryColor),
                          ),
                          Text(
                            "NID Number: ${nidNumberTextController.text}",
                            style:
                                TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                          ),
                          Text(
                            "Correction Type: ${selectedCorrectionType.description}",
                            style:
                                TextStyle(fontSize: Dimensions.FONT_SIZE_SMALL),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SpaceVerticalMedium(),
                  Row(
                    children: [
                      InfoCell(
                          title: "অ্যামাউণ্ট",
                          text: "৳ ${ammountTextController.text}"),
                      SpaceHorizontalMedium(),
                      InfoCell(title: "কমিশন", text: "৳ ${chargeAmount}"),
                    ],
                  ),
                  Row(
                    children: [
                      InfoCell(
                        title: "টোটাল অ্যামাউণ্ট",
                        text:
                            "৳ ${double.parse(ammountTextController.text) + chargeAmount}",
                      ),
                      SpaceHorizontalMedium(),
                      InfoCell(
                          title: "নতুন ব্যালেন্স ",
                          text:
                              "৳ ${walletBanance - (double.parse(ammountTextController.text) + chargeAmount)}"),
                    ],
                  ),
                  // Row(
                  //   children: [
                  //     InfoCell(title: "অ্যামাউণ্ট", text: "৳ 200.00"),
                  //     SpaceHorizontalMedium(),
                  //     InfoCell(title: "কমিশন", text: "-"),
                  //   ],
                  // ),
                  Expanded(
                    child: Container(
                      child: GestureDetector(
                        onTap: () =>
                            Get.offAll(RouteHelper.getDashboardRoute()),
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                alignment: Alignment.bottomCenter,
                                child: Icon(
                                  Icons.home,
                                  color: PrimaryColor,
                                  size: 36,
                                ),
                              ),
                            ),
                            Text(
                              "হোম",
                              style: TextStyle(
                                fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                                color: PrimaryColor,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )),
            ),
          ),
        ),
      ),
    ));
  }

  void getErrorDialog() {
    Get.dialog(AppDialog(
      padding: EdgeInsets.only(top: 10),
      child: Container(
        child: Container(
          constraints: BoxConstraints(
            minHeight: 100,
            minWidth: double.infinity,
          ),
          child: Container(
              // color: Colors.red,
              child: Column(
            children: [
              Container(
                  height: 125,
                  width: 140,
                  // color: Colors.pink,
                  child: Image(
                    image: AssetImage(ImageConstants.logo_tap),
                  )),
              SpaceVerticalMedium(),
              Text(
                'আপনার দেওয়া পিন নাম্বারটি সঠিক নয়। অনুগ্রহ করে সঠিক পিন নাম্বার দিন।',
                textAlign: TextAlign.center,
              ),
              SpaceVerticalMedium(),
              GestureDetector(
                onTap: () {
                  Get.back();
                  nidFeesPayment();
                },
                child: CardWrap(
                  cardWidth: double.maxFinite,
                  cardHeight: 51,
                  color: ErrorColor,
                  child: Container(
                    child: Center(
                        child: Text(
                      "আবার চেষ্টা করুন",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_LARGE,
                          color: BtnTextColor),
                    )),
                  ),
                ),
              )
            ],
          )),
        ),
      ),
    ));
  }
}
