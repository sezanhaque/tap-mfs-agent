import 'package:mfs_agent/data/model/response/language_model.dart';
import 'package:mfs_agent/util/images.dart';

class AppConstants {
  static const String APP_NAME = 'MFS Agent';

  static const String BASE_URL = 'https://test.6amtech.com/multivendor-efood';
  static const String CONFIG_URI = '/api/v1/config';
  static const String LOGIN_URI = '/api/v1/auth/vendor/login';
  static const String FORGET_PASSWORD_URI = '/api/v1/auth/vendor/forgot-password';
  static const String VERIFY_TOKEN_URI = '/api/v1/auth/vendor/verify-token';
  static const String RESET_PASSWORD_URI = '/api/v1/auth/vendor/reset-password';
  static const String TOKEN_URI = '/api/v1/vendor/cm-firebase-token';
  static const String ALL_ORDERS_URI = '/api/v1/vendor/all-orders?token=';
  static const String CURRENT_ORDERS_URI = '/api/v1/vendor/current-orders?token=';
  static const String LATEST_ORDERS_URI = '/api/v1/vendor/latest-orders?token=';
  static const String ORDER_DETAILS_URI = '/api/v1/vendor/order-details?order_id=';
  static const String UPDATE_ORDER_STATUS_URI = '/api/v1/vendor/update-order-status';
  static const String NOTIFICATION_URI = '/api/v1/vendor/get-notifications';
  static const String PROFILE_URI = '/api/v1/vendor/profile?token=';
  static const String UPDATE_PROFILE_URI = '/api/v1/vendor/update-profile';

  // Shared Key
  static const String THEME = 'theme';
  static const String INTRO = 'intro';
  static const String TOKEN = 'multivendor_restaurant_token';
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

  static List<LanguageModel> languages = [
    LanguageModel(imageUrl: Images.english, languageName: 'English', countryCode: 'US', languageCode: 'en'),
    LanguageModel(imageUrl: Images.arabic, languageName: 'Bengali', countryCode: 'BN', languageCode: 'bn'),
  ];
}
