import 'package:get/get.dart';
import 'package:mfs_agent/view/screens/about/about_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_circular_success_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_document_camera_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_document_photo_selection_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_document_preview_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_image_preview_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_nid_camera_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_nid_info_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_nid_instructions.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_other_info_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_pin_input_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_second_step_start_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_selfie_camera_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_selfie_instruction_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/reg_shop_camera_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/registration_complete_screen.dart';
import 'package:mfs_agent/view/screens/auth/registration/technical_error_screen.dart';
import 'package:mfs_agent/view/screens/auth/sign-in/sign_in_screen.dart';
import 'package:mfs_agent/view/screens/auth/usercheck/operator_selection_screen.dart';
import 'package:mfs_agent/view/screens/auth/usercheck/otp_input_screen.dart';
import 'package:mfs_agent/view/screens/auth/usercheck/terms_conditions_screen.dart';
import 'package:mfs_agent/view/screens/auth/usercheck/user_status_mobile_number_input_screen.dart';
import 'package:mfs_agent/view/screens/billpay/billpay_amount_input_screen.dart';
import 'package:mfs_agent/view/screens/billpay/billpay_info_confirm_screen.dart';
import 'package:mfs_agent/view/screens/billpay/billpay_info_input_screen.dart';
import 'package:mfs_agent/view/screens/billpay/billpay_main_screen.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_reg_mobile_number_input_screen.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_reg_operator_selection_screen.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_reg_otp_input_screen.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_reg_terms_conditions_screen.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_reg_main_screen.dart';
import 'package:mfs_agent/view/screens/customer_registration/customer_reg_other_info_screen.dart';
import 'package:mfs_agent/view/screens/dashboard/dashboard_screen.dart';
import 'package:mfs_agent/view/screens/home/notification.dart';
import 'package:mfs_agent/view/screens/home/qrcode.dart';
import 'package:mfs_agent/view/screens/pin_change/pin_change_screen.dart';
import 'package:mfs_agent/view/screens/registration/forget_pin.dart';
import 'package:mfs_agent/view/screens/registration/info_extract.dart';
import 'package:mfs_agent/view/screens/registration/nid_info_complete.dart';
import 'package:mfs_agent/view/screens/registration/shop_image.dart';
import 'package:mfs_agent/view/screens/splash/splash_screen.dart';
import 'package:mfs_agent/view/screens/tap_limit/tap_limit_screen.dart';

class RouteHelper {
  static const String initial = '/';
  static const String splash = '/splash';

  static const String userStatus = '/user-status';
  static const String operatorSelection = '/operator-selection';
  static const String otpInput = '/otp-input';
  static const String termsConditions = '/terms-conditions';
  static const String signIn = '/sign-in';
  static const String dashboard = '/dashboard';
  static const String forgotPin = '/forget-pin';
  static const String pinChange = '/pin-change';
  static const String about = '/about';
  static const String tapLimit = '/tap-limit';

  static const String pinInputForRegistration = '/pin-input-for-registration';
  static const String regSuccessScreen = '/reg-first-step-complete';
  static const String registrationStart = '/reg-start';
  static const String registrationNidInstruction = '/reg-nid-instruction';
  static const String registrationNidCamera = '/reg-nid-camera';
  static const String regSelfieCapture = '/reg-selfie-camera';
  static const String registrationImagePreview = '/reg-image-preview';
  static const String regDocumentCamera = '/reg-document-camera';
  static const String regDocumentCameraPreview = '/reg-document-camera-preview';
  static const String regShopCameraScreen = '/reg-shop-camera-screen';

  static const String technicalError = '/technical-error';
  static const String nidInfo = '/nid-info';
  static const String regSelfieInstruction = '/reg-selfie-instruction';
  static const String nidInfoComplete = '/nid-info-complete';
  static const String registrationComplete = '/reg-complete';
  static const String otherInformation = '/other-information';
  static const String regDocumentPhotoSelection = '/document-photo-selection';
  static const String showImage = '/show-image';
  static const String infoExtract = '/info-extract';
  static const String qrCode = '/qr-code';
  static const String notification = '/notification';

  //customer onboarding
  static const String customerRegMainScreen = '/customer-reg-main-screen';

  static const String customerRegMobileNumberInput =
      '/customer-reg-mobile-number-input';

  static const String customerRegOperatorSelection =
      '/customer-reg-operator-selection';

  static const String customerRegOtpInput = '/customer-reg-otp-input';
  static const String customerRegTermsAndCondition =
      '/customer-reg-terms-conditions';
  static const String customerRegOtherInfo = '/customer-reg-other-info';

  //billpay
  static const String billpayMainScreeen = '/bill-pay-main-screen';
  static const String feesInfoInputScreen = '/fees-info-input-screen';
  static const String feesInfoConfirmationScreen =
      '/fees-info-confirmation-screen';
  static const String billAmountInputScreen = '/bill_amount_input_screen';

  static String getInitialRoute() => '$initial';

  static String getSplashRoute() => '$splash';

  static String getSignInRoute(String userMobileNumber) =>
      '$signIn?mobile=$userMobileNumber';

  static String getDashboardRoute() => '$dashboard';

  static String getUserStatusRoute() => '$userStatus';

  static String getOperatorSelectionRoute() => '$operatorSelection';

  static String getOtpInputRoute() => '$otpInput';

  static String getTermsConditionsRoute() => '$termsConditions';

  static String getForgotPinRoute() => '$forgotPin';

  static String getPinChange() => '$pinChange';

  static String getTapLimit() => '$tapLimit';

  static String getAbout() => '$about';

  static String getPinInputForRegRoute() => '$pinInputForRegistration';

  static String getRegSuccessScreenRoute(String message, String buttonTitle,
          String fromPage, String userPin) =>
      '$regSuccessScreen?message=$message&buttonTitle=$buttonTitle&fromPage=$fromPage&userPin=$userPin';

  static String getRegSecondStepStartScreen() => '$registrationStart';

  static String getRegNidCameraRoute(String imageType) =>
      '$registrationNidCamera?imageType=$imageType';

  static String getRegImagePreviewRoute(String imageType) =>
      '$registrationImagePreview?imageType=$imageType';

  static String getRegDocumentCameraRoute(String imageType) =>
      '$regDocumentCamera?imageType=$imageType';

  static String getRegDocumentPreviewRoute(String imageType) =>
      '$regDocumentCameraPreview?imageType=$imageType';

  static String getRegSelfieCaptureRoute() => '$regSelfieCapture';

  static String getRegistrationNidPinRoute() => '$registrationNidInstruction';

  static String getTechnicalErrorRoute(
          String message, String buttonTitle, String fromPage) =>
      '$technicalError?message=$message&buttonTitle=$buttonTitle&fromPage=$fromPage';

  static String getNidInfoRoute() => '$nidInfo';

  static String getSelfieInstructionRoute() => '$regSelfieInstruction';

  static String getNidInfoCompleteRoute() => '$nidInfoComplete';

  static String getRegistrationCompleteRoute() => '$registrationComplete';

  static String getOtherInformationRoute() => '$otherInformation';

  static String getRegShopCameraRoute() => '$regShopCameraScreen';

  static String getRegDocumentPhotoSelectionRoute(String imageType) =>
      '$regDocumentPhotoSelection?imageType=$imageType';

  static String getShowImageRoute() => '$showImage';

  static String getInfoExtractRoute() => '$infoExtract';

  static String getQrCodeRoute() => '$qrCode';

  static String getNotificationRoute() => '$notification';

  static String getBillpayMainScreeenRoute() => '$billpayMainScreeen';

  static String getFeesInfoInputScreen() => '$feesInfoInputScreen';

  static String getFeesInfoConfirmationScreen() =>
      '$feesInfoConfirmationScreen';

  static String getBillAmountInputScreen() => '$billAmountInputScreen';

  static String getCustomerRegMainScreenRoute() => '$customerRegMainScreen';

  static String getCustomerRegMobileNumberRoute() =>
      '$customerRegMobileNumberInput';

  static String getCustomerRegOperatorSelectionRoute() =>
      '$customerRegOperatorSelection';

  static String getCustomerRegOtpInputRoute() => '$customerRegOtpInput';

  static String getCustomerRegTermsRoute() => '$customerRegTermsAndCondition';

  static String getCustomerRegOtherInfoRoute() => '$customerRegOtherInfo';

  static List<GetPage> routes = [
    GetPage(
      name: initial,
      page: () => SignInScreen(
        userPhoneNumber: Get.parameters['mobile'],
      ),
    ) /*DashboardScreen(pageIndex: 0))*/,
    GetPage(name: splash, page: () => SplashScreen()),
    GetPage(name: userStatus, page: () => UserStatusMobileNumberInputScreen()),
    GetPage(name: operatorSelection, page: () => OperatorSelectionScreen()),
    GetPage(name: otpInput, page: () => OtpInputScreen()),
    GetPage(
      name: signIn,
      page: () => SignInScreen(
        userPhoneNumber: Get.parameters['mobile'],
      ),
    ),
    GetPage(name: dashboard, page: () => DashboardScreen(pageIndex: 0)),
    GetPage(name: termsConditions, page: () => TermsConditionsScreen()),
    GetPage(name: pinInputForRegistration, page: () => RegPinInputScreen()),
    GetPage(
      name: regSuccessScreen,
      page: () => RegCircularSuccessScreen(
        message: Get.parameters['message'],
        buttonTitle: Get.parameters['buttonTitle'],
        fromPage: Get.parameters['fromPage'],
        userPin: Get.parameters['userPin'],
      ),
    ),
    GetPage(name: registrationStart, page: () => RegSecondStepStartScreen()),
    GetPage(
      name: registrationNidCamera,
      page: () => RegNidCameraScreen(
        imageType: Get.parameters['imageType'],
      ),
    ),
    GetPage(
      name: registrationImagePreview,
      page: () => RegistrationImagePreviewScreen(
        imageType: Get.parameters['imageType'],
      ),
    ),
    GetPage(
      name: regSelfieCapture,
      page: () => RegSelfieCameraScreen(),
    ),
    GetPage(
        name: registrationNidInstruction,
        page: () => RegNidInstructionsScreen()),
    GetPage(
      name: technicalError,
      page: () => TechnicalError(
        message: Get.parameters['message'],
        buttonTitle: Get.parameters['buttonTitle'],
        fromPage: Get.parameters['fromPage'],
      ),
    ),
    GetPage(name: nidInfo, page: () => RegNidInfoScreen()),
    GetPage(
        name: regSelfieInstruction, page: () => RegSelfieInstructionScreen()),
    GetPage(name: nidInfoComplete, page: () => NidInfoComplete()),
    GetPage(
        name: registrationComplete, page: () => RegistrationCompleteScreen()),
    GetPage(name: otherInformation, page: () => RegOtherInfoScreen()),
    GetPage(
        name: regDocumentPhotoSelection,
        page: () => RegDocumentPhotoSelectionScreen(
              imageType: Get.parameters['imageType'],
            )),
    GetPage(
      name: regDocumentCamera,
      page: () => RegDocumentCameraScreen(
        imageType: Get.parameters['imageType'],
      ),
    ),
    GetPage(
      name: regDocumentCameraPreview,
      page: () => RegDocumentCameraPreviewScreen(
        imageType: Get.parameters['imageType'],
      ),
    ),
    GetPage(name: regShopCameraScreen, page: () => RegShopCameraScreen()),
    GetPage(name: showImage, page: () => ShopImage()),
    GetPage(name: infoExtract, page: () => InfoExtract()),
    GetPage(name: qrCode, page: () => QrCode()),
    GetPage(name: notification, page: () => Notification()),
    GetPage(name: forgotPin, page: () => ForgetPin()),
    GetPage(name: pinChange, page: () => PinChangeScreen()),
    GetPage(name: about, page: () => AboutScreen()),
    GetPage(name: tapLimit, page: () => TapLimitScreen()),

    // billpay
    GetPage(name: billpayMainScreeen, page: () => BillScreen()),
    GetPage(name: feesInfoInputScreen, page: () => BillPayInfoInputScreen()),
    GetPage(
        name: feesInfoConfirmationScreen,
        page: () => BillPayInfoConfirmScreen()),
    GetPage(name: billAmountInputScreen, page: () => BillAmountInputScreen()),

    GetPage(
        name: customerRegMainScreen,
        page: () => CustomerRegistartionMainScreen()),
    GetPage(
        name: customerRegMobileNumberInput,
        page: () => CustomerRegMobileNumberInputScreen()),
    GetPage(
        name: customerRegOperatorSelection,
        page: () => CustomerRegOperatorSelectionScreen()),
    GetPage(name: customerRegOtpInput, page: () => CustomerRegOtpInputScreen()),
    GetPage(
        name: customerRegTermsAndCondition,
        page: () => CustomerRegTermsConditionsScreen()),
    GetPage(
        name: customerRegOtherInfo,
        page: () => CustomerRegOtherInfoScreen()),

    /*GetPage(name: language, page: () => LanguageScreen(fromSettings: Get.parameters['page'] == 'settings')),
    GetPage(name: verification, page: () => VerificationScreen(number: Get.parameters['number'])),
    GetPage(name: main, page: () => DashboardScreen(
      pageIndex: Get.parameters['page'] == 'home' ? 0 : Get.parameters['page'] == 'favourite' ? 1
          : Get.parameters['page'] == 'cart' ? 2 : Get.parameters['page'] == 'order' ? 3 : Get.parameters['page'] == 'menu' ? 4 : 0,
    )),
    GetPage(name: forgotPin, page: () => ForgetPassScreen()),
    GetPage(name: resetPassword, page: () => NewPassScreen(
      resetToken: Get.parameters['token'], number: Get.parameters['phone'], fromPasswordChange: Get.parameters['page'] == 'password-change',
    )),
    */ /*GetPage(name: orderDetails, page: () {
      return Get.arguments != null ? Get.arguments : OrderDetailsScreen(orderId: int.parse(Get.parameters['id']), orderModel: null);
    }),*/ /*
    GetPage(name: profile, page: () => ProfileScreen()),
    GetPage(name: updateProfile, page: () => UpdateProfileScreen()),
    GetPage(name: notification, page: () => NotificationScreen()),*/
  ];
}
