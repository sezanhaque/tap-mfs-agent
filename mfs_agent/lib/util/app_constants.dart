// ignore_for_file: constant_identifier_names, camel_case_types, non_constant_identifier_names

import 'package:agentapp/controller/localization_controller.dart';
import 'package:agentapp/data/model/response/language_model.dart';
import 'package:agentapp/util/image_constants.dart';
import 'package:get/get.dart';

enum APP_MODE { MOCK, STAGING, PRODUCTION, UAT }

class AppConstants {
  static const APP_MODE app_mode = APP_MODE.PRODUCTION;

  static const String APP_NAME = 'Trust And Pay Agent';

  /// Mostly used this package name for calling platform specific code
  static const String APP_PACKAGE_NAME = 'com.trustandpay.agentapp';

  static String BASE_URL = app_mode == APP_MODE.MOCK
      ? "https://mwstaging.tapbd.com/agent_middleware-0.0.1-SNAPSHOT"
      : app_mode == APP_MODE.STAGING
      ? "https://mwstaging.tapbd.com/agent_middleware-0.0.14-TESTING"
      : app_mode == APP_MODE.UAT
      ? "https://api.tapbd.com/agent_middleware-0.0.1-UAT"
      : "https://api.tapbd.com/agent_middleware-0.0.15-RELEASE";

  static String TERMS_AND_CONDITIONS_URL =
      AppConstants
              .languages[Get.find<LocalizationController>().selectedIndex]
              .languageCode ==
          "en"
      ? "https://api.tapbd.com/agent-terms-and-conditions-en.html"
      : "https://api.tapbd.com/agent-terms-and-conditions-bn.html";

  static String CUSTOMER_REG_TERMS_EN =
      "https://api.tapbd.com/agent-customer-acquisition-terms-and-conditions-en.html";
  static String CUSTOMER_REG_TERMS_BN =
      "https://api.tapbd.com/agent-customer-acquisition-terms-and-conditions-bn.html";

  static String APP_DOMAIN = "https://api.tapbd.com/";

  static String FEES_BILLER_ICON_SOURCE =
      "https://api.tapbd.com/images/biller-icon/";

  // Manually adding Wada Insurance
  static Map<String, String> WADA_INSURANCE = {
    "ICON": "https://www.waadaa.insure/static/media/waadaa_banner.0c1d8506.jpg",
    "HEALTH_AND_LIFE_URL":
        "https://www.waadaa.insure/buy?policy_for=tapagent&pay_method=tap",
    "POLICY_CLAIM_URL": "https://www.waadaa.insure/claim",
    "TRACK_CLAIM": "https://www.waadaa.insure/track-claim",
  };

  static const String ABOUT_LINK = "https://trustaxiatapay.com/about-us/";
  static const String VISIT_WEB_SITE_LINK = "https://trustaxiatapay.com";
  static String PRIVACY_POLICY_LINK =
      AppConstants
              .languages[Get.find<LocalizationController>().selectedIndex]
              .languageCode ==
          "en"
      ? "https://api.tapbd.com/privacy-policy-en.html"
      : "https://api.tapbd.com/privacy-policy-bn.html";

  /// Application-layer AES-256-CBC payload encryption
  /// (data/api/encryption_interceptor.dart — mirrors the Customer App's
  /// security/net/EncryptionInterceptor).
  /// Single-line kill switch: flip to false if the server middleware isn't
  /// decrypting yet (the Flutter analog of the Customer App's
  /// BuildConfig.ENCRYPTION_ENABLED gradle flag).
  static const bool ENCRYPTION_ENABLED = true;

  /* Payload-encryption endpoint allowlist (data/api/encryption_interceptor.dart).
     NON-EMPTY: only these endpoints get encrypted headers + request body and a
     decrypted response; every other endpoint passes through fully untouched.
     EMPTY: every endpoint is encrypted/decrypted. Values are the relative API
     paths (path segment only — no query string); endpoints with {path}
     placeholders won't match after substitution — list their static prefix or
     keep them out. Mirrors ApiVariables.API_ENCRYPTION_ALLOWLIST in the
     Customer App byte-for-byte. */
  static const Set<String> API_ENCRYPTION_ALLOWLIST = {
    CUSTOMER_CHECK_URI,
    CHECK_DEVICE,
    DEVICE_VALIDATE_OTP_URI,
    LOGIN_URI,
    SIGN_OUT,
    GET_FORCE_UPDATE_CONFIG,

    // GET endpoints whose query params travel encrypted inside a single `data`
    // param (data/api/services/*, via EncryptedQueryPayload). Listing a path
    // here also switches on header encryption + response-envelope decryption
    // for it, so these must land together with the middleware deploy.
    USER_PRESENCE,
    USER_REGISTRATION_STATUS,
    USER_TYPE,
    RECEIPT_DOWNLOAD,

    // Add Money
    accountListUri,
    addMoneyChargeUri,
    tblAddMoneyInitUri,
    tblAddMoneyCompleteUri,

    // Agent / Distributor
    BALANCE_CHECK,
    DSO_NUMBER,

    // App Config
    CONFIG_DATA,

    // Army Recruitment
    GET_ARMY_RECRUIT_FEES_LIST,
    FETCH_ARMY_RECRUIT_BILL,
    POST_ARMY_RECRUIT_PAY_BILL,

    // Cash In
    CASH_IN,

    // EkPay
    EKPAY_BILL,
    EKPAY_PAYMENT,

    // Fee / Charge
    BILL_CHARGE,
    GETFEESANDCHARGES,
    GET_FEES_AND_COMMISSION,

    // Fund Transfer
    // NOTE: the account-list endpoint is already covered by `accountListUri`
    // above — it and `fund_transfer_bank_account_list` are the same path.
    getBankList, // /bank/bank_list — not in allowlist
    bank_link_account, // /bank/link_account — not in allowlist
    bank_unlink_account, // /bank/delink_account — not in allowlist
    fund_transfer_fee, // /bank/transfer_fee — not in allowlist
    fund_transfer, // /bank/fund_transfer — not in allowlist
    func_transfer_history, // /bank/transfer_bank_list — not in allowlist
    // Merchant Pay
    MERCHANT_PAYMENT,

    // NID
    NID_SERVICES_LIST,
    NID_FEE_PAYMENT,
    NID_FEE_CHARGES,

    // OTP
    GENERATE_OTP_URI,
    VALIDATE_OTP_URI,

    // Receipt
    GET_RECEIPT_CONFIG_DATA,

    // Registration
    CUSTOMER_PHOTO_UPLOAD_URI,
    CUSTOMER_REGISTRATION_URI,

    // B2B
    B2b_REFUND,

    // Mini Statement
    MINI_STATEMENT,

    // Token History
    FETCH_TOKEN_SERVICE_LIST,
    FETCH_PREPAID_TOKENS,

    // Tuition Payment
    GET_INSTITUTIONS,
    GET_INSTITUTION_LIST,
    INSTITUTION_CONFIG_DATA,
    GET_INSTITUTION_PREVIEW_PAYMENT,
    SUBMIT_INSTITUTE_PAYMENT,
    TUITION_PAYMENT,

    // User Account
    PIN_UPDATE,

    // Utility
    GET_UTILITIES, // Legacy
    GET_UTILITY_LIST_PAYLOAD,
    FETCH_UTILITY_BILL_DETAILS, // /fetch-bill — not in allowlist
    SUBMIT_UTILITY_PAYMENT, // /pay-bill — not in allowlist
  };

  /* Bare paths (no query string) for the endpoints whose params are carried by a
     typed EncryptedQueryPayload. The allowlist above matches on the path only,
     so a constant with `?param=` baked in could never match. */
  static const String USER_PRESENCE = "/user_presence";
  static const String USER_REGISTRATION_STATUS = "/GetUserRegistrationStatus";
  static const String RECEIPT_DOWNLOAD = "/receipt_download";
  static const String CUSTOMER_CHECK_URI = "/checkUser";
  static const String CHECK_DEVICE = "/check-device";
  static const String GENERATE_OTP_URI = "/generate-otp";
  static const String VALIDATE_OTP_URI = "/validate-otp";
  static const String DEVICE_VALIDATE_OTP_URI = "/device-validate-otp";
  static const String LOGIN_URI = '/login';
  static const String GET_FORCE_UPDATE_CONFIG = "/get-service-config";

  static const String AGENT_NID_UPLOAD_URI = '/nidUpload';
  static const String REG_AGENT_URI = '/agent_registration_kyc';

  static const String BALANCE_CHECK = '/check_balance';
  static const String DSO_NUMBER = '/GetAgentDistributorData';
  static const String USER_TYPE = '/user_type';
  static const String CONFIG_DATA = '/config-data';

  static const String PIN_UPDATE = '/update_pin';

  static const String CUSTOMER_NID_UPLOAD_URI = '/nidUpload';
  static const String CUSTOMER_PHOTO_UPLOAD_URI = '/kycRegistration';
  static const String CUSTOMER_REGISTRATION_URI = '/user_basic_registration';

  static const String NID_SERVICES_LIST = '/nid_services';
  static const String NID_FEE_PAYMENT = '/nid_payment';
  static const String NID_FEE_CHARGES = '/nid_fee_amount';
  static const String BILL_CHARGE = '/fee_charge';
  static const String DESCO_PREPAID_CONFIRMATION_BREAKDOWN =
      '/desco_prepaid_bill';
  static const String NESCO_PREPAID_CONFIRMATION_BREAKDOWN =
      '/nesco_prepaid_bill';

  // Add Money APIs
  static const String accountListUri = '/bank/account_list';
  static const String addMoneyChargeUri = '/bank/add_money_fee';
  static const String tblAddMoneyInitUri = '/bank/add_money_init';
  static const String tblAddMoneyCompleteUri = '/bank/add_money_complete';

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
  static const String TOPIC = 'agentapp';
  static const String ZONE_ID = 'zoneId';
  static const String DEVICE_ID = 'deviceId';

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

  static const String SIGN_OUT = "/signOut";

  /// Institute Bill Payment Apis
  static const String GET_INSTITUTIONS = "/getInstitution";
  static const String GET_INSTITUTION_LIST = "/institute/institution-list";
  static const String INSTITUTION_CONFIG_DATA = "/institute/config-data";
  static const String GET_INSTITUTION_PREVIEW_PAYMENT =
      "/institute/preview-payment";
  static const String GET_INSTITUTION_FEE_CHARGE = '/fee_charge';
  static const String SUBMIT_INSTITUTE_PAYMENT = '/institute/payment';

  // _____ Utility Bill Payment Apis: Start _____
  static const String UTILITY_BILL_PREFIX = "/api/utility/v1";
  static const String GET_UTILITY_LIST_PAYLOAD =
      "$UTILITY_BILL_PREFIX/partners-with-config";
  static const String FETCH_UTILITY_BILL_DETAILS = "/fetch-bill";
  static const String SUBMIT_UTILITY_PAYMENT = "/pay-bill";

  // _____ Utility Bill Payment Apis: End _____

  // _____ Token History Apis: Start _____

  static const String FETCH_TOKEN_SERVICE_LIST = "/fetchTokens";
  static const String FETCH_PREPAID_TOKENS = "/api/v1/prepaid-token/fetch";

  // _____ Token History Apis: End _____

  //bill apis
  static const String GET_UTILITIES = "/getUtility";
  static const String GET_INSURANCE_COMPANIES = "/getInsurance";
  static const String CASH_IN = "/cash-in";
  static const String TUITION_PAYMENT = "/tuitionPayment";
  static const String MAKE_TUITION_PAYMENT = "/make_tuition_payment";
  static const String FETCH_TUITION_DETAILS = "/fetch_tuition_details";
  static const String INSURANCE_PAYMENT = "/insurancePayment";
  static const String B2b_REFUND = "/p2p";
  static const String DPDC_BILL_CHECK = "/dpdc_bill";
  static const String DESCOPostPaidBILL_CHECK = "/desco_postpaid_bill";
  static const String NESCOPostPaidBILL_CHECK = "/nesco_bill";
  static const String SubmitDESCOPostPaid = "/desco_postpaid_pay";
  static const String SubmitDESCOPrePaid = "/desco_prepaid";
  static const String SubmitNESCOPrePaid = "/nesco_prepaid";
  static const String SubmitDPDCPostPaid = "/dpdc_pay";
  static const String DPDCPostPaidReceipt =
      "/dpdc_postpaid_details?transactionId=";
  static const String DPDCPrepaidFetch = "/dpdc_prepaid_bill";
  static const String DPDCPrepaidSubmit = "/dpdc_prepaid_pay";
  static const String DPDCPrepaidReceipt = "/dpdcpr_details?transactionId=";
  static const String BPDBPRFetch = "/bpdb_prepaid_fetch";
  static const String BPDBPRBillSubmit = "/bpdb_prepaid";
  static const String BPDBPRReceipt = "/bpdb_details?transactionId=";
  static const String NESCOPrepaidBillCheck = "/nesco_prepaid_bill";
  static const String NESCOPrepaidBillSubmit = "/nesco_prepaid";
  static const String NESCOPostpaidBillCheck = "/nesco_bill";
  static const String NESCOPostpaidBillSubmit = "/nesco_postpaid";
  static const String SubmitREBPrepaid = "/reb_prepaid";
  static const String REBPrepaidPendingList = "/reb_pending_list";
  static const String REBPrepaidRetry = "/reb_prepaid_retry?transactionId=";
  static const String REBPrepaidReceipt = "/reb_details?transactionId=";
  static const String REBPostpaidBill = "/reb_bill";
  static const String REBPostpaidSubmit = "/reb_postpaid";
  static const String REBPostpaidReceipt = "/rebpo_details?transactionId=";
  static const String StatementReceipt = "/receipt_get_details";
  static const String EKPAY_BILL = "/ekpay_bill";
  static const String EKPAY_PAYMENT = "/api/utility/v1/ekpay_payment";
  static const String GETFEESANDCHARGES =
      "/GetFeesAndChargesWithCommissionDetail";
  static const String GET_FEES_AND_COMMISSION = "/get-fee-and-commision";
  static const String GET_DESCO_FEES_AND_CHARGES = "/fee_charge";
  static const String MERCHANT_PAYMENT = "/merchant_payment";

  // API for Army Recruitment Fees: Start

  static const String ARMY_RECRUITMENT_FEES = "/recruitment";
  static const String GET_ARMY_RECRUIT_FEES_LIST =
      "$ARMY_RECRUITMENT_FEES/get-circular-list";
  static const String FETCH_ARMY_RECRUIT_BILL =
      "$ARMY_RECRUITMENT_FEES/get-bill";
  static const String POST_ARMY_RECRUIT_PAY_BILL =
      "$ARMY_RECRUITMENT_FEES/pay-bill";

  // API for Army Recruitment Fees: End

  static const String MINI_STATEMENT = "/mini_statement";
  static const String GET_RECEIPT_CONFIG_DATA = "/receipt_get_config_data";

  // Fund Transfer
  static const String getBankList = "/bank/bank_list";
  static const String fund_transfer_bank_account_list = "/bank/account_list";
  static const String bank_link_account = "/bank/link_account";
  static const String bank_unlink_account = "/bank/delink_account";
  static const String fund_transfer_fee = "/bank/transfer_fee";
  static const String fund_transfer = "/bank/fund_transfer";
  static const String func_transfer_history = "/bank/transfer_bank_list";

  static const String FIRST_REG_DONE = "first_reg_done";
  static const String READY_VERSION = "ready_version";

  static const String API_KEY = "d51f9d7e-8b8a-4a4e-8de3-ba980667a75b";

  static const int CHECK_USER_OTP_TIMEOUT = 180;
  static const String RECEIPT_IMAGE_ALBUM_NAME = "TAP";

  //regex
  static var BD_PHONE_REGEX = RegExp(r'(^(01){1}[3456789]{1}(\d){8})$');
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
    'December',
  ];
  static List<LanguageModel> languages = [
    LanguageModel(
      imageUrl: ImageConstants.english,
      languageName: 'English',
      countryCode: 'US',
      languageCode: 'en',
    ),
    LanguageModel(
      imageUrl: ImageConstants.arabic,
      languageName: 'বাংলা',
      countryCode: 'BN',
      languageCode: 'bn',
    ),
  ];
  static List<String> MAPolicyTypes = [
    "Premium",
    "Application",
    "Repayment of Loan",
    "Repayment of APL",
    "Reinstatement (Auto surrender)",
    "Reinstatement (Lapse)",
    "Balance Premium",
  ];

  static String getDeviceTypeString() {
    if (GetPlatform.isAndroid) {
      return "ANDROID";
    } else if (GetPlatform.isIOS) {
      return "IOS";
    } else {
      return "";
    }
  }
}
