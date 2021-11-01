import 'package:get/get.dart';
import 'package:mfs_agent/data/model/response/language_model.dart';
import 'package:mfs_agent/util/image_constants.dart';

class AppConstants {
  static const bool isProduction = false;
  static const String APP_NAME = 'tap Agent';

  static const String BASE_URL = isProduction
      ? "https://mwstaging.tadlbd.com/agent_middleware-0.0.1-SNAPSHOT"
      : 'https://mwstaging.tadlbd.com/agent_middleware-0.0.1-TESTING';

  static const String AGENT_MIDDLEWARE = "";
  static const String API_MIDDLEWARE = "";

  static const String REG_USER_PRESENCE_CHECK_URI =
      AGENT_MIDDLEWARE + "/user_presence?userNumber=";
  static const String GENERATE_OTP_URI = AGENT_MIDDLEWARE + "/generate-otp";
  static const String VALIDATE_OTP_URI = AGENT_MIDDLEWARE + "/validate-otp";
  static const String LOGIN_URI = AGENT_MIDDLEWARE + '/login';

  static const String AGENT_NID_UPLOAD_URI = AGENT_MIDDLEWARE + '/nidUpload';
  static const String REG_AGENT_URI =
      AGENT_MIDDLEWARE + '/agent_registration_kyc';

  static const String BALANCE_CHECK = AGENT_MIDDLEWARE + '/check_balance';
  static const String DSO_NUMBER =
      AGENT_MIDDLEWARE + '/GetAgentDistributorData';

  static const String PIN_UPDATE = AGENT_MIDDLEWARE + '/update_pin';

  static const String CUSTOMER_CHECK_URI =
      API_MIDDLEWARE + "/checkUser?msisdn=";
  static const String CUSTOMER_REG_CHECK_URI =
      AGENT_MIDDLEWARE + "/GetUserRegistrationStatus?userNumber=";
  static const String CUSTOMER_NID_UPLOAD_URI = AGENT_MIDDLEWARE + '/nidUpload';
  static const String CUSTOMER_PHOTO_UPLOAD_URI =
      AGENT_MIDDLEWARE + '/ekyc_verify';
  static const String CUSTOMER_REGISTRATION_URI =
      AGENT_MIDDLEWARE + '/user_basic_registration';

  static const String NID_SERVICES_LIST = AGENT_MIDDLEWARE + '/nid_services';
  static const String NID_FEE_PAYMENT = AGENT_MIDDLEWARE + '/nid_payment';
  static const String BILL_CHARGE = AGENT_MIDDLEWARE + '/fee_charge';
  static const String DESCO_PREPAID_CONFIRMATION_BREAKDOWN =
      AGENT_MIDDLEWARE + '/desco_prepaid_bill';

  //old Project API URLS
  static const String CONFIG_URI = '/api/v1/config';
  static const String FORGET_PASSWORD_URI =
      '/api/v1/auth/vendor/forgot-password';
  static const String VERIFY_TOKEN_URI = '/api/v1/auth/vendor/verify-token';
  static const String RESET_PASSWORD_URI = '/api/v1/auth/vendor/reset-password';
  static const String TOKEN_URI = '/api/v1/vendor/cm-firebase-token';
  static const String ALL_ORDERS_URI = '/api/v1/vendor/all-orders?token=';
  static const String CURRENT_ORDERS_URI =
      '/api/v1/vendor/current-orders?token=';
  static const String LATEST_ORDERS_URI = '/api/v1/vendor/latest-orders?token=';
  static const String ORDER_DETAILS_URI =
      '/api/v1/vendor/order-details?order_id=';
  static const String UPDATE_ORDER_STATUS_URI =
      '/api/v1/vendor/update-order-status';
  static const String NOTIFICATION_URI = '/api/v1/vendor/get-notifications';
  static const String PROFILE_URI = '/api/v1/vendor/profile?token=';
  static const String UPDATE_PROFILE_URI = '/api/v1/vendor/update-profile';

  // Shared Key
  static const String USER_MOBILE_NUMBER = "user_mobile_number";
  static const String USER_MNO = "user_mno";
  static const String AGENT_USER_NAME = "agent_user_name";

  static const String THEME = 'theme';
  static const String INTRO = 'intro';
  static const String TOKEN = 'mfs_agent_user_token';
  static const String COUNTRY_CODE = 'country_code';
  static const String LANGUAGE_CODE = 'language_code';
  static const String CART_LIST = 'cart_list';
  static const String USER_PASSWORD = 'user_password';
  static const String USER_ADDRESS = 'user_address';
  static const String USER_NUMBER = 'user_number';
  static const String NOTIFICATION = 'notification';
  static const String SEARCH_HISTORY = 'search_history';
  static const String TOPIC = 'mfs_agent';
  static const String ZONE_ID = 'zoneId';

  static const String REGISTRATION_SERVICE_NAME = "REGISTRATION";
  static const String REG_IMAGE_TYPE_SELFIE = "selfie-image";
  static const String REG_IMAGE_TYPE_CUSTOMER = "customer-image";
  static const String REG_IMAGE_TYPE_NID_FRONT = "nid-front-image";
  static const String REG_IMAGE_TYPE_NID_BACK = "nid-back-image";
  static const String REG_IMAGE_TYPE_TRADE_LICENSE = "trade-license-image";
  static const String REG_IMAGE_TYPE_TIN_CERT = "tin-certificate-image";
  static const String REG_IMAGE_TYPE_SHOP = "shop-image";

  static const String FROM_REG_FIRST_STEP = "reg_first_step";
  static const String FROM_REG_SECOND_STEP = "reg_second_step";

  static const String CUSTOMER_CARE_NUMBER = "16733";

  static const String USER_STATUS_PRESENT = "PRESENT";
  static const String USER_STATUS_NOT_FOUND = "NOTFOUND";
  static const String VERIFICATION_STATUS_NOT_FOUND = "NOTFOUND";
  static const String VERIFICATION_STATUS_PENDING = "PENDING";

  static const String CUST_REG_BASIC_STEP = "cust_reg_basic";
  static const String CUST_REG_NID_STEP = "cust_reg_nid";
  static const String CUST_REG_PHOTO_STEP = "cust_reg_photo";

  static const String SIGN_OUT = "signOut";

  //bill apis
  static const String GET_INSTITUTIONS = AGENT_MIDDLEWARE + "/getInstitution";
  static const String GET_UTILITIES = API_MIDDLEWARE + "/getUtility";
  static const String GET_INSURANCE_COMPANIES =
      AGENT_MIDDLEWARE + "/getInsurance";
  static const String CASH_IN = AGENT_MIDDLEWARE + "/cash-in";
  static const String TUITION_PAYMENT = AGENT_MIDDLEWARE + "/tuitionPayment";
  static const String INSURANCE_PAYMENT =
      AGENT_MIDDLEWARE + "/insurancePayment";
  static const String B2b_REFUND = AGENT_MIDDLEWARE + "/p2p";
  static const String DPDCBILL_CHECK = API_MIDDLEWARE + "/dpdc_bill";
  static const String DESCOPostPaidBILL_CHECK = API_MIDDLEWARE + "/desco_bill";
  static const String DESCOPostPaidSumbit = API_MIDDLEWARE + "/desco_postpaid";
  static const String DESCOPrePaidSumbit = API_MIDDLEWARE + "/desco_prepaid";

  static const String MINI_STATEMENT = AGENT_MIDDLEWARE + "/mini_statement";

  static const String FIRST_REG_DONE = "first_reg_done";

  //regex
  static var BD_PHONE_REGEX = RegExp(r'(^(8801){1}[3456789]{1}(\d){8})$');
  static List<String> Months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];
  static List<LanguageModel> languages = [
    LanguageModel(
        imageUrl: ImageConstants.english,
        languageName: 'English',
        countryCode: 'US',
        languageCode: 'en'),
    LanguageModel(
        imageUrl: ImageConstants.arabic,
        languageName: 'Bengali',
        countryCode: 'BN',
        languageCode: 'bn'),
  ];

  static String getDeviceTypeString() {
    if (GetPlatform.isAndroid)
      return "ANDROID";
    else if (GetPlatform.isIOS)
      return "IOS";
    else
      return "";
  }
}
