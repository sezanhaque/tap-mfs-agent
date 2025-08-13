import 'package:agentapp/binding/army_recrt_fees_binding.dart';
import 'package:agentapp/binding/token_history_binding.dart';
import 'package:agentapp/binding/utility_bill_binding.dart';
import 'package:agentapp/view/screens/about/about_screen.dart';
import 'package:agentapp/view/screens/about/about_web_view_screen.dart';
import 'package:agentapp/view/screens/auth/pin_input_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_circular_success_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_document_camera_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_document_photo_selection_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_document_preview_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_image_preview_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_nid_camera_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_nid_info_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_nid_instructions.dart';
import 'package:agentapp/view/screens/auth/registration/reg_other_info_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_pin_input_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_second_step_start_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_selfie_camera_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_selfie_instruction_screen.dart';
import 'package:agentapp/view/screens/auth/registration/reg_shop_camera_screen.dart';
import 'package:agentapp/view/screens/auth/registration/registration_complete_screen.dart';
import 'package:agentapp/view/screens/auth/registration/technical_error_screen.dart';
import 'package:agentapp/view/screens/auth/sign-in/sign_in_screen.dart';
import 'package:agentapp/view/screens/auth/usercheck/otp_input_screen.dart';
import 'package:agentapp/view/screens/auth/usercheck/terms_conditions_screen.dart';
import 'package:agentapp/view/screens/auth/usercheck/user_on_boarding_screen.dart';
import 'package:agentapp/view/screens/auth/usercheck/user_status_mobile_number_input_screen.dart';
import 'package:agentapp/view/screens/customer_registration/customer_reg_image_preview_screen.dart';
import 'package:agentapp/view/screens/customer_registration/customer_reg_mobile_number_input_screen.dart';
import 'package:agentapp/view/screens/customer_registration/customer_reg_nid_camera_screen.dart';
import 'package:agentapp/view/screens/customer_registration/customer_reg_nid_info_screen.dart';
import 'package:agentapp/view/screens/customer_registration/customer_reg_other_info_screen.dart';
import 'package:agentapp/view/screens/customer_registration/customer_reg_otp_input_screen.dart';
import 'package:agentapp/view/screens/customer_registration/customer_reg_photo_camera_screen.dart';
import 'package:agentapp/view/screens/customer_registration/customer_reg_photo_instruction_screen.dart';
import 'package:agentapp/view/screens/customer_registration/customer_reg_second_step_complete_screen.dart';
import 'package:agentapp/view/screens/customer_registration/customer_reg_terms_conditions_screen.dart';
import 'package:agentapp/view/screens/dashboard/dashboard_screen.dart';
import 'package:agentapp/view/screens/home/notification.dart';
import 'package:agentapp/view/screens/home/qrcode_screen.dart';
import 'package:agentapp/view/screens/home/receipt_details_screen.dart';
import 'package:agentapp/view/screens/pin_change/pin_change_screen.dart';
import 'package:agentapp/view/screens/registration/forget_pin.dart';
import 'package:agentapp/view/screens/registration/info_extract.dart';
import 'package:agentapp/view/screens/registration/nid_info_complete.dart';
import 'package:agentapp/view/screens/registration/shop_image.dart';
import 'package:agentapp/view/screens/splash/splash_screen.dart';
import 'package:agentapp/view/screens/tap_limit/tap_limit_screen.dart';
import 'package:agentapp/view/screens/token_history/token_input_screen.dart';
import 'package:agentapp/view/screens/token_history/token_list_screen.dart';
import 'package:agentapp/view/screens/token_history/token_service_list_screen.dart';
import 'package:agentapp/view/screens/transactions/army_recruitment_fees/army_recrt_fees_list_screen.dart';
import 'package:agentapp/view/screens/transactions/billpay_main_screen.dart';
import 'package:agentapp/view/screens/transactions/utility_bills/utility_bill_confirm_screen.dart';
import 'package:agentapp/view/screens/transactions/utility_bills/utility_bill_dynamic_input_screen.dart';
import 'package:agentapp/view/screens/transactions/utility_bills/utility_bill_input_amounts_screen.dart';
import 'package:agentapp/view/screens/transactions/utility_bills/utility_bill_list_screen.dart';
import 'package:agentapp/view/screens/transactions/utility_bills/utility_submit_screen.dart';
import 'package:agentapp/view/screens/transactions/fees_main_screen.dart';
import 'package:agentapp/view/screens/transactions/reb_prepaid_receipt.dart';
import 'package:agentapp/view/screens/transactions/reb_prepaid_screen.dart';
import 'package:agentapp/view/screens/transactions/sub_utilities_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_amount_input_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_b2b_types_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_companies.dart';
import 'package:agentapp/view/screens/transactions/trns_company_terms.dart';
import 'package:agentapp/view/screens/transactions/trns_info_confirm_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_info_input_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_institute/trns_institute_config_data_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_institute/trns_institute_confirm_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_institute/trns_institute_dynamic_input_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_institute/trns_institute_list_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_otp_confirmation_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_submit_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_waadaa_insure_screen.dart';
import 'package:agentapp/view/screens/transactions/trns_waadaa_insure_web_view_screen.dart';
import 'package:get/get.dart';

import '../view/screens/transactions/army_recruitment_fees/army_recrt_fees_confirm_screen.dart';
import '../view/screens/transactions/army_recruitment_fees/army_recrt_fees_input_screen.dart';
import '../view/screens/transactions/army_recruitment_fees/army_recrt_fees_submit_screen.dart';

class RouteHelper {
  static const String _initial = '/';
  static const String _splash = '/splash';

  static const String _userStatusMobileNumberInput =
      '/user-status-mobile-number-input';
  static const String _otpInput = '/otp-input';
  static const String _termsConditions = '/terms-conditions';
  static const String _signIn = '/sign-in';
  static const String _dashboard = '/dashboard';
  static const String _forgotPin = '/forget-pin';
  static const String _pinChange = '/pin-change';
  static const String _about = '/about';
  static const String _aboutWebView = '/about-web-view';
  static const String _tapLimit = '/trustaxiatapay-limit';
  static const String _pinInput = '/pin-input';

  static const String _pinInputForRegistration = '/pin-input-for-registration';
  static const String _regSuccessScreen = '/reg-first-step-complete';
  static const String _registrationStart = '/reg-start';
  static const String _registrationNidInstruction = '/reg-nid-instruction';
  static const String _registrationNidCamera = '/reg-nid-camera';
  static const String _regSelfieCapture = '/reg-selfie-camera';
  static const String _registrationImagePreview = '/reg-image-preview';
  static const String _regDocumentCamera = '/reg-document-camera';
  static const String _regDocumentCameraPreview =
      '/reg-document-camera-preview';
  static const String _regShopCameraScreen = '/reg-shop-camera-screen';

  static const String _onBoardingScreen = '/on-boarding-screen';

  static const String _technicalError = '/technical-error';
  static const String _nidInfo = '/nid-info';
  static const String _regSelfieInstruction = '/reg-selfie-instruction';
  static const String _nidInfoComplete = '/nid-info-complete';
  static const String _registrationComplete = '/reg-complete';
  static const String _otherInformation = '/other-information';
  static const String _regDocumentPhotoSelection = '/document-photo-selection';
  static const String _showImage = '/show-image';
  static const String _infoExtract = '/info-extract';
  static const String _qrCode = '/qr-code';

  //static const String _qrCodeReader = '/qr-code-reader';
  static const String _notification = '/notification';

  //customer onboarding
  static const String _customerRegMobileNumberInput =
      '/customer-reg-mobile-number-input';
  static const String _customerRegOtpInput = '/customer-reg-otp-input';
  static const String _customerRegTerms = '/customer-reg-terms';
  static const String _customerRegOtherInfo = '/customer-reg-other-info';

  static const String _customerRegNidCamera = '/customer-reg-nid-camera';
  static const String _customerRegImagePreview = '/customer-reg-image-preview';
  static const String _customerRegNidInfo = '/customer-reg-nid-info';
  static const String _customerRegPhotoInstruction =
      '/customer-reg-photo-instruction';
  static const String _customerRegPhotoCamera = '/customer-reg-photo-camera';
  static const String _customerRegSecondStepComplete =
      '/customer-reg-second-step-complete';

  //transactions
  static const String _billpayMainScreeen = '/bill-pay-main-screen';
  static const String _feesMainScreeen = '/fees-main-screen';
  static const String _trnsInfoInputScreen = '/trns-info-input-screen';
  static const String _trnsInfoConfirmationScreen =
      '/trns-info-confirmation-screen';
  static const String _trnsOtpConfirmationScreen =
      '/trns-otp-confirmation-screen';
  static const String _trnsAmountInputScreen = '/trns_amount_input_screen';
  static const String _trnsSubmitScreen = '/trns_submit_screen';
  static const String _trnsCompaniesScreen = '/trns_companies_screen';
  static const String _trnsCompanyTermsScreen = '/trns_company_terms_screen';
  static const String _subUtilitiesScreen = '/sub_utilities_screen';
  static const String _b2bTypesScreen = '/b2bTypes_screen';
  static const String _rebPrepaid = '/reb-prepaid';
  static const String _rebPrepaidReceipt = '/reb-prepaid-receipt';
  static const String _waadaaInsureScreen = "/wada-insurance";
  static const String _waadaaInsureWebViewScreen = "/wada-insurance-web-view";

  /// _____ Institution Bill Payment: Start _____

  static const String _trnsInstituteListScreen = '/trns_institute_list_screen';
  static const String _trnsInstituteConfigDataScreen =
      '/trns_institute_config_data_screen';
  static const String _trnsInstituteDynamicInputScreen =
      '/trns_institute_dynamic_input_screen';
  static const String _trnsInstituteConfirmScreen =
      '/trns_institute_confirm_screen';

  /// _____ Institution Bill Payment: End _____

  /// _____ Utility Bill Payment: Start _____

  static const String _utilityBillListScreen = '/trns_utility_bill_list_screen';

  static const String _utilityBillDynamicInputScreen =
      '/trns_utility_bill_dynamic_input_screen';

  static const String _utilityBillConfirmScreen =
      '/trns_utility_bill_confirm_screen';

  static const String _utilityBillInputAmountsScreen =
      '/trns_utility_bill_input_amounts_screen';

  static const String _utilityBillSubmitScreen =
      '/trns_utility_bill_submit_screen';

  /// _____ Utility Bill Payment: End _____

  // _____ Token History: Stard _____
  static const String _tokenServiceList = '/token-service-list';
  static String getTokenServiceListRoute() => _tokenServiceList;

  static const String _tokenInputScreen = '/token-input-screen';
  static String getTokenInputScreenRoute() => '$_tokenInputScreen';

  static const String _tokenListScreen = '/token-list-screen';
  static String getTokenListScreenRoute() => '$_tokenListScreen';
  // _____ Token History: End _____

  // Army Recruitment Fees: Start
  static const String _armyRecruitmentFeesListScreen =
      '/army-recruitment-fees-list-screen';

  static String getArmyRecruitmentFeesListScreenRoute() =>
      '$_armyRecruitmentFeesListScreen';

  static const String _armyRecruitmentFeesInputScreen =
      '/army-recruitment-fees-input-screen';

  static String getArmyRecruitmentFeesInputScreenRoute() =>
      '$_armyRecruitmentFeesInputScreen';

  static const String _armyRecruitmentFeesConfigScreen =
      '/army-recruitment-fees-config-screen';

  static String getArmyRecruitmentFeesConfigScreenRoute() =>
      '$_armyRecruitmentFeesConfigScreen';

  static const String _armyRecruitmentFeesSubmitScreen =
      '/army-recruitment-fees-submit-screen';

  static String getArmyRecruitmentFeesSubmitScreenRoute() =>
      '$_armyRecruitmentFeesSubmitScreen';
  // Army Recruitment Fees: End

  static const String _receiptDetails = '/receipt_details';

  static String getReceiptDetailsRoute() => _receiptDetails;

  static String getInitialRoute() => '$_initial';

  static String getSplashRoute() => '$_splash';

  static String getSignInRoute(String? userMobileNumber) =>
      '$_signIn?mobile=$userMobileNumber';

  static String getDashboardRoute() => '$_dashboard';

  static String getUserMobileNumberInputRoute() =>
      '$_userStatusMobileNumberInput';

  static String getOtpInputRoute() {
    return '$_otpInput';
  }

  static String getPinInputRoute() => '$_pinInput';

  static String getTermsConditionsRoute() => '$_termsConditions';

  static String getForgotPinRoute() => '$_forgotPin';

  static String getPinChange() => '$_pinChange';

  static String getTapLimit() => '$_tapLimit';

  static String getAbout() => '$_about';
  static String getAboutWebView() => '$_aboutWebView';

  static String getPinInputForRegRoute() => '$_pinInputForRegistration';

  static String getRegSuccessScreenRoute(String message, String buttonTitle,
          String fromPage, String userPin) =>
      '$_regSuccessScreen?message=$message&buttonTitle=$buttonTitle&fromPage=$fromPage&userPin=$userPin';

  static String getRegSecondStepStartScreen() => '$_registrationStart';

  static String getRegNidCameraRoute(String? imageType) =>
      '$_registrationNidCamera?imageType=$imageType';

  static String getRegImagePreviewRoute(String? imageType) =>
      '$_registrationImagePreview?imageType=$imageType';

  static String getRegDocumentCameraRoute(String? imageType) =>
      '$_regDocumentCamera?imageType=$imageType';

  static String getRegDocumentPreviewRoute(String? imageType) =>
      '$_regDocumentCameraPreview?imageType=$imageType';

  static String getRegSelfieCaptureRoute() => '$_regSelfieCapture';

  static String getRegistrationNidPinRoute() => '$_registrationNidInstruction';

  static String getTechnicalErrorRoute(
          String? message, String buttonTitle, String fromPage) =>
      '$_technicalError?message=$message&buttonTitle=$buttonTitle&fromPage=$fromPage';

  static String getNidInfoRoute() => '$_nidInfo';

  static String getSelfieInstructionRoute() => '$_regSelfieInstruction';

  static String getNidInfoCompleteRoute() => '$_nidInfoComplete';

  static String getRegistrationCompleteRoute() => '$_registrationComplete';

  static String getOtherInformationRoute() => '$_otherInformation';

  static String getRegShopCameraRoute() => '$_regShopCameraScreen';

  static String getOnBoardingRoute() => '$_onBoardingScreen';

  static String getRegDocumentPhotoSelectionRoute(String imageType) =>
      '$_regDocumentPhotoSelection?imageType=$imageType';

  static String getShowImageRoute() => '$_showImage';

  static String getInfoExtractRoute() => '$_infoExtract';

  static String getQrCodeRoute(String businessName, String phoneNumber) =>
      '$_qrCode?businessName=$businessName&phoneNumber=$phoneNumber';

  //static String getQrReaderRoute() => '$_qrCodeReader';

  static String getNotificationRoute() => '$_notification';

  static String getBillpayMainScreeenRoute() => '$_billpayMainScreeen';

  static String getfeesMainScreeenRoute() => '$_feesMainScreeen';

  static String getTrnsInfoInputScreen(int trnsType) =>
      '$_trnsInfoInputScreen?trnsType=$trnsType';

  static String getTrnsInfoConfirmationScreen(int trnsType) =>
      '$_trnsInfoConfirmationScreen?trnsType=$trnsType';

  static String getTrnsOtpConfirmScreen(int trnsType) =>
      '$_trnsOtpConfirmationScreen?trnsType=$trnsType';

  static String getTrnsAmountInputScreen(int trnsType) =>
      '$_trnsAmountInputScreen?trnsType=$trnsType';

  static String getTrnsCompaniesScreen(int trnsType) =>
      '$_trnsCompaniesScreen?trnsType=$trnsType';

  static String getTrnsCompanyTermsScreen(int trnsType) =>
      '$_trnsCompanyTermsScreen?trnsType=$trnsType';

  static String getSubUtilitiesScreen(int? categoryID) =>
      '$_subUtilitiesScreen?categoryID=$categoryID';

  static String getB2bTypesScreen() => '$_b2bTypesScreen';

  static String getTrnsSubmitScreen(int trnsType) =>
      '$_trnsSubmitScreen?trnsType=$trnsType';

  static String getCustomerRegMobileNumberRoute() =>
      '$_customerRegMobileNumberInput';

  static String getCustomerRegOtpInputRoute() => '$_customerRegOtpInput';

  static String getCustomerRegTermsRoute() => '$_customerRegTerms';

  static String getCustomerRegOtherInfoRoute() => '$_customerRegOtherInfo';

  static String getCustomerRegNidCameraRoute(String imageType) =>
      '$_customerRegNidCamera?imageType=$imageType';

  static String getCustomerRegImagePreviewRoute(String? imageType) =>
      '$_customerRegImagePreview?imageType=$imageType';

  static String getCustomerRegNidInfoRoute() => '$_customerRegNidInfo';

  static String getCustomerRegPhotoInstructionRoute() =>
      '$_customerRegPhotoInstruction';

  static String getCustomerRegPhotoCameraRoute() => '$_customerRegPhotoCamera';

  static String getCustomerRegSecondStepCompleteRoute() =>
      '$_customerRegSecondStepComplete';

  static String getREBPrepaidRoute(int trnsType) =>
      '$_rebPrepaid?trnsType=$trnsType';

  static String getREBPrepaidReceipt(int trnsType) =>
      '$_rebPrepaidReceipt?trnsType=$trnsType';

  static String getWaadaaInsureScreen(int trnsType) =>
      '$_waadaaInsureScreen?trnsType=$trnsType';

  static String getWaadaaInsureWebViewScreen(int trnsType, String? url) =>
      '$_waadaaInsureWebViewScreen?trnsType=$trnsType&url=$url';

  /// _____ Institute Bill Payment: Start _____

  static String getTrnsInstituteListScreen() => _trnsInstituteListScreen;
  static String getTrnsInstituteConfigDataScreen() =>
      _trnsInstituteConfigDataScreen;
  static String getTrnsInstituteDynamicInputScreen() =>
      _trnsInstituteDynamicInputScreen;
  static String getTrnsInstituteConfirmScreen() => _trnsInstituteConfirmScreen;

  /// _____ Institute Bill Payment: End _____

  /// _____ Utility Bill Payment: Start _____

  static String getTrnsUtilityBillListScreen() => "$_utilityBillListScreen";

  static String getTrnsUtilityBillDynamicInputScreen() =>
      "$_utilityBillDynamicInputScreen";

  static String getTrnsUtilityBillConfirmScreen() =>
      "$_utilityBillConfirmScreen";

  static String getTrnsUtilityBillInputAmountsScreen() =>
      "$_utilityBillInputAmountsScreen";

  static String getTrnsUtilityBillSubmitScreen() => "$_utilityBillSubmitScreen";

  /// _____ Utility Bill Payment: End _____

  static List<GetPage> routes = [
    GetPage(
      name: _initial,
      page: () => SignInScreen(
        userPhoneNumber: Get.parameters['mobile'],
      ),
    ) /*DashboardScreen(pageIndex: 0))*/,
    GetPage(
      name: _splash,
      page: () => SplashScreen(),
    ),
    GetPage(
      name: _userStatusMobileNumberInput,
      page: () => UserStatusMobileNumberInputScreen(),
    ),

    GetPage(
      name: _otpInput,
      page: () => OtpInputScreen(),
    ),

    GetPage(
      name: _pinInput,
      page: () => PinInputScreen(),
    ),
    GetPage(
      name: _signIn,
      page: () => SignInScreen(
        userPhoneNumber: Get.parameters['mobile'],
      ),
    ),
    GetPage(
      name: _dashboard,
      page: () => DashboardScreen(pageIndex: 0),
    ),
    GetPage(
      name: _termsConditions,
      page: () => TermsConditionsScreen(),
    ),
    GetPage(
      name: _pinInputForRegistration,
      page: () => RegPinInputScreen(),
    ),
    GetPage(
      name: _regSuccessScreen,
      page: () => RegCircularSuccessScreen(
        message: Get.parameters['message'],
        buttonTitle: Get.parameters['buttonTitle'],
        fromPage: Get.parameters['fromPage'],
        userPin: Get.parameters['userPin'],
      ),
    ),
    GetPage(
      name: _registrationStart,
      page: () => RegSecondStepStartScreen(),
    ),
    GetPage(
      name: _registrationNidCamera,
      page: () => RegNidCameraScreen(
        imageType: Get.parameters['imageType'],
      ),
    ),
    GetPage(
      name: _registrationImagePreview,
      page: () => RegistrationImagePreviewScreen(
        imageType: Get.parameters['imageType'],
      ),
    ),
    GetPage(
      name: _regSelfieCapture,
      page: () => RegSelfieCameraScreen(),
    ),
    GetPage(
        name: _registrationNidInstruction,
        page: () => RegNidInstructionsScreen()),
    GetPage(
      name: _technicalError,
      page: () => TechnicalErrorScreen(
        message: Get.parameters['message'],
        buttonTitle: Get.parameters['buttonTitle'],
        fromPage: Get.parameters['fromPage'],
      ),
    ),
    GetPage(
      name: _nidInfo,
      page: () => RegNidInfoScreen(),
    ),
    GetPage(
      name: _regSelfieInstruction,
      page: () => RegSelfieInstructionScreen(),
    ),
    GetPage(
      name: _nidInfoComplete,
      page: () => NidInfoComplete(),
    ),
    GetPage(
      name: _registrationComplete,
      page: () => RegistrationCompleteScreen(),
    ),
    GetPage(
      name: _otherInformation,
      page: () => RegOtherInfoScreen(),
    ),
    GetPage(
        name: _regDocumentPhotoSelection,
        page: () => RegDocumentPhotoSelectionScreen(
              imageType: Get.parameters['imageType'],
            )),
    GetPage(
      name: _regDocumentCamera,
      page: () => RegDocumentCameraScreen(
        imageType: Get.parameters['imageType'],
      ),
    ),
    GetPage(
      name: _regDocumentCameraPreview,
      page: () => RegDocumentCameraPreviewScreen(
        imageType: Get.parameters['imageType'],
      ),
    ),
    GetPage(
      name: _regShopCameraScreen,
      page: () => RegShopCameraScreen(),
    ),
    GetPage(
      name: _onBoardingScreen,
      page: () => UserOnBoardingScreen(),
    ),
    GetPage(
      name: _showImage,
      page: () => ShopImage(),
    ),
    GetPage(
      name: _infoExtract,
      page: () => InfoExtract(),
    ),
    GetPage(
      name: _qrCode,
      page: () => QrCodeScreen(
        Get.parameters['businessName'],
        Get.parameters['phoneNumber'],
      ),
    ),
    GetPage(
      name: _notification,
      page: () => Notifications(),
    ),
    GetPage(
      name: _forgotPin,
      page: () => ForgetPin(),
    ),
    GetPage(
      name: _pinChange,
      page: () => PinChangeScreen(),
    ),
    GetPage(
      name: _about,
      page: () => AboutScreen(),
    ),
    GetPage(
      name: _aboutWebView,
      page: () => AboutWebView(),
    ),
    GetPage(
      name: _tapLimit,
      page: () => TapLimitScreen(),
    ),

    // fees
    GetPage(
      name: _feesMainScreeen,
      page: () => FeesScreen(),
    ),

    // billpay
    GetPage(
      name: _billpayMainScreeen,
      page: () => BillScreen(),
    ),
    GetPage(
      name: _trnsInfoInputScreen,
      page: () => TrnsPayInfoInputScreen(),
    ),
    GetPage(
        name: _trnsInfoConfirmationScreen, page: () => TrnsInfoConfirmScreen()),
    GetPage(
        name: _trnsOtpConfirmationScreen,
        page: () => TrnsOtpConfirmationScreen()),
    GetPage(name: _trnsAmountInputScreen, page: () => TrnsAmountInputScreen()),
    GetPage(name: _trnsSubmitScreen, page: () => TrnsSubmitScreen()),
    GetPage(name: _trnsCompaniesScreen, page: () => TrnsCompaniesScreen()),
    GetPage(
        name: _trnsCompanyTermsScreen, page: () => TrnsCompanyTermsScreen()),
    GetPage(name: _subUtilitiesScreen, page: () => SubUtilitiesScreen()),
    GetPage(name: _b2bTypesScreen, page: () => TrnsB2bTypesScreen()),

    GetPage(
      name: _customerRegMobileNumberInput,
      page: () => CustomerRegMobileNumberInputScreen(),
    ),

    GetPage(
      name: _customerRegOtpInput,
      page: () => CustomerRegOtpInputScreen(),
    ),

    GetPage(
      name: _customerRegTerms,
      page: () => CustomerRegTermsConditionsScreen(),
    ),

    GetPage(
      name: _customerRegOtherInfo,
      page: () => CustomerRegOtherInfoScreen(),
    ),

    GetPage(
      name: _customerRegNidCamera,
      page: () =>
          CustomerRegNidCameraScreen(imageType: Get.parameters['imageType']),
    ),
    GetPage(
      name: _customerRegImagePreview,
      page: () =>
          CustomerRegImagePreviewScreen(imageType: Get.parameters['imageType']),
    ),
    GetPage(
      name: _customerRegNidInfo,
      page: () => CustomerRegNidInfoScreen(),
    ),
    GetPage(
      name: _customerRegPhotoInstruction,
      page: () => CustomerRegPhotoInstructionScreen(),
    ),
    GetPage(
      name: _customerRegPhotoCamera,
      page: () => CustomerRegPhotoCameraScreen(),
    ),
    GetPage(
      name: _customerRegSecondStepComplete,
      page: () => CustomerRegSecondStepCompleteScreen(),
    ),

    GetPage(
      name: _rebPrepaid,
      page: () => REBPrepaidScreen(),
    ),

    GetPage(
      name: _rebPrepaidReceipt,
      page: () => REBPrepaidReceipt(),
    ),

    GetPage(name: _waadaaInsureScreen, page: () => TrnsWaadaaInsureScreen()),
    GetPage(
        name: _waadaaInsureWebViewScreen,
        page: () => TrnsWaadaaInsureScreenWebView()),

    /// _____ Institute Bill Payment: Start _____

    GetPage(
        name: _trnsInstituteListScreen, page: () => TrnsInstituteListScreen()),

    GetPage(
        name: _trnsInstituteConfigDataScreen,
        page: () => TrnsInstituteConfigDataScreen()),

    GetPage(
        name: _trnsInstituteDynamicInputScreen,
        page: () => TrnsInstituteDynamicInputScreen(
              fieldList: [],
            )),

    GetPage(
        name: _trnsInstituteConfirmScreen,
        page: () => TrnsInstituteConfirmScreen()),

    /// _____ Institute Bill Payment: End _____

    /// _____ Utility Bill Payment: Start _____

    GetPage(
        name: _utilityBillListScreen,
        page: () => UtilityBillListScreen(),
        binding: UtilityBillBinding()),

    GetPage(
        name: _utilityBillDynamicInputScreen,
        page: () => UtilityBillDynamicInputScreen()),

    GetPage(
        name: _utilityBillConfirmScreen,
        page: () => UtilityBillConfirmScreen()),

    GetPage(
        name: _utilityBillInputAmountsScreen,
        page: () => UtilityBillInputAmountsScreen()),

    GetPage(
        name: _utilityBillSubmitScreen, page: () => UtilityBillSubmitScreen()),

    /// _____ Utility Bill Payment: End _____

    GetPage(name: _receiptDetails, page: () => ReceiptDetailsScreen()),

    GetPage(
      name: _tokenServiceList,
      page: () => TokenServiceListScreen(),
      binding: TokenHistoryBinding(),
    ),

    GetPage(
      name: _tokenInputScreen,
      page: () => TokenInputScreen(),
    ),

    GetPage(
      name: _tokenListScreen,
      page: () => TokenListScreen(),
    ),

    // Army Recruitment Fees: Start

    GetPage(
      name: _armyRecruitmentFeesListScreen,
      page: () => ArmyRecrtFeesListScreen(),
      binding: ArmyRecrtFeesBinding(),
    ),

    GetPage(
      name: _armyRecruitmentFeesInputScreen,
      page: () => ArmyRecrtFeesInputScreen(),
    ),

    GetPage(
      name: _armyRecruitmentFeesConfigScreen,
      page: () => ArmyRecrtFeesConfirmScreen(),
    ),

    GetPage(
      name: _armyRecruitmentFeesSubmitScreen,
      page: () => ArmyRecrtFeesSubmitScreen(),
    ),
    // Army Recruitment Fees: End

    /*GetPage(
      name: _qrCodeReader,
      page: () => QrReaderScreen(),
    ),*/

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
