import 'package:get/get_connect/http/src/response/response.dart';

import '../data/api/api_result.dart';
import 'app_utlis.dart';

/// Utility class for API operations.
class ApiUtils {
  static final ApiUtils _instance = ApiUtils._internal();

  ApiUtils._internal();

  factory ApiUtils() {
    return _instance;
  }

  /// Checks if the response is OK.
  static bool isOk(Response response) => response.statusCode == 200;

  /// Converts the body to a map.
  static Map<String, dynamic>? asMap(dynamic body) =>
      body is Map ? Map<String, dynamic>.from(body) : null;

  /// Creates a failure result.
  static ApiFailure<T> failure<T>(Response response) => ApiFailure<T>(
    message: getResponseMessage(response),
    statusCode: response.statusCode,
  );

  /// A malformed element must not take down the whole list, so entries that
  /// fail to decode are skipped rather than thrown.
  static ApiResult<List<T>> decodeList<T>(
    Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (!isOk(response)) return failure(response);

    final dynamic body = response.body;
    if (body == null) return ApiSuccess(<T>[]);
    if (body is! List) return failure(response);

    final items = <T>[];
    for (final entry in body) {
      final map = asMap(entry);
      if (map == null) continue;
      try {
        items.add(fromJson(map));
      } catch (_) {
        continue;
      }
    }
    return ApiSuccess(items);
  }

  /// Decodes the object from the response.
  static ApiResult<T> decodeObject<T>(
    Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (!isOk(response)) return failure(response);

    final map = asMap(response.body);
    if (map == null) return failure(response);

    try {
      return ApiSuccess(fromJson(map));
    } catch (_) {
      return failure(response);
    }
  }
}
