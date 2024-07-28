import 'package:get/get_connect/http/src/response/response.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

/// Function to get message from api response.
///
/// It will check if the response body has a
/// message or error value or it will
/// return default error message.
String getResponseMessage(Response response) {
  if (!response?.body['message'].isNullOrEmpty()) {
    return response?.body["message"];
  } else if (!response?.body['error'].isNullOrEmpty()) {
    return response?.body['error'];
  }

  return "something_went_wrong".tr;
}

bool isNullEmptyOrFalse(var o) => o == null || false == o || "" == o;

/// Extension on Object to check
extension Extension on Object {
  /// If the object is Null / Empty
  bool isNullOrEmpty() => this == null || this == '';

  /// If the object is Null / Empty / False
  bool isNullEmptyOrFalse() => this == null || this == '' || !this;

  /// If the object is Null / Empty / Zero / False
  bool isNullEmptyZeroOrFalse() =>
      this == null || this == '' || !this || this == 0;
}

/// Extension on Object to check
extension StringExtensions on String {
  /// If the string is Null / Empty
  bool isNullOrEmpty() => this == null || this == '';
}

/// Converts a regex pattern string to a Flutter RegExp object.
RegExp convertToFlutterRegExp(String pattern) {
  return RegExp(pattern);
}
