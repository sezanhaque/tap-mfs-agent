import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../util/app_constants.dart';
import '../../security/risk_signals_client.dart';

/// Attaches the app's regular headers to every request.
///
/// The Dio analog of the two `GetConnect` request modifiers this replaces, and of
/// the Customer App's header interceptor in `NetworkModule.kt`. Registered FIRST
/// so the payload-encryption interceptor downstream sees the final header set and
/// can encrypt the allowlisted values.
///
/// `Content-Type` is deliberately left untouched here. Dio only writes that
/// header itself for `FormData` bodies (where it overwrites whatever is set with
/// the boundary form) — for a normal body it merely READS `options.contentType`
/// to decide whether to JSON-encode. Removing it therefore sent the request with
/// no Content-Type at all (server side defaults that to
/// `application/octet-stream`) and made the transformer fall back to
/// form-url-encoding the body. It stays plaintext for the middleware because
/// `EncryptionInterceptor.defaultEncryptedHeaders` does not list it.
///
/// `X-Risk-Signals` carries soft client-side fraud-risk findings for backend
/// scoring — same header name and JSON shape as the Customer App (see the native
/// `RiskSignalStore`); these are never hard blocks on the client.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class AuthHeaderInterceptor extends Interceptor {
  AuthHeaderInterceptor({
    required this.sharedPreferences,
    RiskSignalsClient? riskSignals,
  }) : _riskSignals = riskSignals ?? RiskSignalsClient();

  final SharedPreferences sharedPreferences;
  final RiskSignalsClient _riskSignals;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = sharedPreferences.getString(AppConstants.TOKEN);
    final String? deviceId = sharedPreferences.getString(AppConstants.DEVICE_ID);
    final String? msisdn =
        sharedPreferences.getString(AppConstants.USER_MOBILE_NUMBER);

    // Shared-prefs values win over anything the call site passed — the previous
    // GetConnect request modifier ran AFTER per-request headers were applied and
    // overwrote them, so keeping that precedence avoids behaviour drift across
    // the ~100 repo call sites that pass their own Authorization/msisdn.
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    if (msisdn != null) {
      options.headers['msisdn'] = msisdn;
    }
    if (deviceId != null) {
      options.headers['deviceId'] = deviceId;
    }
    options.headers['Api-Key'] = AppConstants.API_KEY;

    final String? riskSignals = await _riskSignals.headerJson();
    if (riskSignals != null) {
      options.headers['X-Risk-Signals'] = riskSignals;
    }

    handler.next(options);
  }
}
