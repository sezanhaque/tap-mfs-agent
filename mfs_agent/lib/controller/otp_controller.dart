import 'dart:async';
import 'package:agentapp/controller/user_status_controller.dart';
import 'package:agentapp/data/model/response/response_model.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/route_helper.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/services/sms_consent_service.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:agentapp/view/commonComponents/card.dart';
import 'package:agentapp/view/commonComponents/custom_dialog.dart';
import 'package:agentapp/view/commonComponents/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

/// This class is used to handle the OTP related functionalities.
///
/// It includes methods:
/// - to start the timer,
/// - to get the remaining time,
/// - to initialize the SMS listeners,
/// - to register the otp numbers,
/// - filter the otp code from the message,
/// - handle the otp submission.
/// - to show the otp expired dialog.
/// - to show the otp decline message dialog.
class OtpController extends GetxController {
  final UserStatusController userStatusController =
      Get.find<UserStatusController>();

  final TextEditingController otpTextController = TextEditingController();
  RxInt remainingTime = AppConstants.CHECK_USER_OTP_TIMEOUT.obs;
  RxBool isTimeOut = false.obs;
  RxBool isLoading = false.obs;

  late SmsConsentService _smsConsentService;
  late Timer _timer;
  bool _isTimerStarted = false;
  bool _areSmsListenersInitialized = false;
  Future<void>? _smsListenersInitializationFuture;

  @override
  void onInit() {
    super.onInit();
    initSmsListeners();
  }

  @override
  void onClose() {
    _timer.cancel();
    _smsConsentService.dispose();
    super.onClose();
  }

  /// This method is used to start the timer.
  ///
  /// It sets the remaining time to the timeout value and starts the timer.
  void startTimer() {
    if (_isTimerStarted) {
      return;
    }

    _isTimerStarted = true;
    _timer = Timer.periodic(Duration(seconds: 1), (Timer timer) {
      if (remainingTime.value > 0) {
        remainingTime.value--;
      } else {
        timer.cancel();
        isTimeOut.value = true;
        showOtpExpiredDialog();
      }
    });
  }

  /// This method is used to get the remaining time in minutes and seconds.
  ///
  /// It returns the remaining time in the format of "mm:ss".
  String getRemainingTime() {
    int minutes = remainingTime.value ~/ 60;
    int seconds = remainingTime.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// This method is used to initialize the SMS listeners.
  ///
  /// It creates an instance of the smsConsentForOtpAutoFillService plugin and registers the otp numbers to receive the otp messages.
  ///
  /// It also sets the otpListener to the onMessageReceived method.
  Future<void> initSmsListeners() async {
    if (_smsListenersInitializationFuture != null) {
      await _smsListenersInitializationFuture;
      return;
    }

    _smsListenersInitializationFuture = _initializeSmsListeners();
    await _smsListenersInitializationFuture;
  }

  Future<void> _initializeSmsListeners() async {
    if (_areSmsListenersInitialized) {
      return;
    }

    _smsConsentService = SmsConsentService(
      smsListener: (String code) {
        otpTextController.text = code;
        userStatusController.otp.value = code;
      },
      onSmsConsentDenied: () {
        showMessageDialog(
          isError: true,
          bodyContent: Text(
            'give_otp_read_permission'.tr,
            textAlign: TextAlign.center,
          ),
          footerContent: Text(
            'okay'.tr,
            style: TextStyle(
              fontSize: Dimensions.FONT_SIZE_LARGE,
              color: BtnTextColor,
            ),
          ),
          footerBgColor: ErrorColor,
          footerWidgetOnTap: () {
            Get.back();
            Get.back();
          },
        );
      },
    );

    // Register the phone numbers to receive the otp messages.
    await registerOtpReceiverNumbers();
    _areSmsListenersInitialized = true;
  }

  /// Start the OTP timer and SMS listener, if they are not already running.
  Future<void> prepareForOtpEntry() async {
    startTimer();
    await initSmsListeners();
  }

  /// This method is used to register the phone numbers to receive the otp messages.
  Future<void> registerOtpReceiverNumbers() async {
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: 'tap');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: 'tap.');

    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '16733');

    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '01321170263');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '01321-170263');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '8801321170263');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '8801321-170263');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '+8801321-170263');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '+880 1321-170263');

    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '01552146292');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '01552-146292');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '8801552146292');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '8801552-146292');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '+8801552-146292');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '+880 1552-146292');

    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '01969935565');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '01969-935565');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '8801969935565');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '8801969-935565');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '880 1969-935565');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '+8801969-935565');
    await _smsConsentService.requestSmsConsent(senderPhoneNumber: '+880 1969-935565');
  }

  /// This method is called when sms is received.
  ///
  /// It filters the otp code from the message and sets it to the otpTextController.
  ///
  /// It also sets the otp value in the userStatusController.
  void onMessageReceived(String message) {
    String? formattedOtp = filterOtpCode(message);
    if (formattedOtp != null) {
      otpTextController.text = formattedOtp;
      userStatusController.otp.value = formattedOtp;
    }
  }

  /// This method is used to filter the otp code from the message.
  ///
  /// It returns the otp code if it is present in the message, otherwise it returns null.
  String? filterOtpCode(String message) {
    RegExp regExp = RegExp(r"\d{6}");
    return regExp.hasMatch(message)
        ? regExp.firstMatch(message)?.group(0)
        : null;
  }

  /// This method is used to handle the otp submission.
  Future<void> onOtpSubmit() async {
    isLoading.value = true;

    userStatusController.deviceValidateOtp().then((ResponseModel status) {
      isLoading.value = false;

      if (status.isSuccess) {
        Get.offAllNamed(RouteHelper.getDashboardRoute());
      } else {
        // registerOtpNumbers();
        showCustomSnackBar(status.message);
      }
    });
  }

  /// Check if the otp input fields need to be disabled or not.
  /// If the disableOtpAutoread parameter is present in the parameters and set to 1, then disable the otp input fields.
  ///
  /// Normally for all users, the otp input field is disabled.
  ///
  /// So, parameter disableOtpAutoread will be "0" means this disableOtpAutoread will be false, and the otp input fields will be disabled.
  ///
  /// If the disableOtpAutoread parameter is present in the parameters and set to 1, then enable the otp input fields.
  ///
  /// So, parameter disableOtpAutoread will be "1" means this disableOtpAutoread will be true, and the otp input fields will be enabled.
  bool checkFieldsDisabled() {
    bool disableOtpAutoread = false;
    if (Get.parameters.containsKey('disableOtpAutoread')) {
      disableOtpAutoread = Get.parameters['disableOtpAutoread'] == '1';
    }
    return disableOtpAutoread;
  }

  /// This method is used to show the otp expired dialog.
  void showOtpExpiredDialog() {
    Get.dialog(
      PopScope(
        onPopInvokedWithResult: (didPop, result) => () async {
          if (didPop) {
            Get.back();
            return;
          }
        },
        child: AppDialog(
          // onClose: () {
          //   Get.back();
          // },
          isDismissible: false,
          padding: EdgeInsets.only(top: 10),
          child: Container(
            constraints: BoxConstraints(
              minHeight: 100,
              minWidth: double.infinity,
            ),
            child: Column(
              children: [
                SvgPicture.asset(
                  ImageConstants.TRNS_ALERT,
                  height: 125,
                  fit: BoxFit.fitHeight,
                ),
                SpaceVerticalMedium(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text("otp_expired".tr, textAlign: TextAlign.center),
                ),
                SpaceVerticalMedium(),
                GestureDetector(
                  onTap: () {
                    Get.back();
                    otpTextController.clear();
                    Get.offAllNamed(
                      RouteHelper.getUserMobileNumberInputRoute(),
                    );
                  },
                  child: CardWrap(
                    cardWidth: double.maxFinite,
                    cardHeight: 51,
                    color: ErrorColor,
                    child: Center(
                      child: Text(
                        "try_again".tr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Dimensions.FONT_SIZE_LARGE,
                          color: BtnTextColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}
