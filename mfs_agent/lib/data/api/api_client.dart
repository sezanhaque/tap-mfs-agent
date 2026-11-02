import 'dart:async';
import 'dart:io';

import 'package:agentapp/data/api/interceptors/auth_response_interceptor.dart';
import 'package:agentapp/data/api/interceptors/auth_header_interceptor.dart';
import 'package:agentapp/data/api/interceptors/payload_encryption_interceptor.dart';
import 'package:agentapp/data/model/response/error_response.dart';
import 'package:agentapp/data/security/certificate_pin_verifier.dart';
import 'package:agentapp/data/security/pinned_http_client_factory.dart';
import 'package:agentapp/presentation/connectivity/connectivity_gate_service.dart';
import 'package:agentapp/services/telemetry.dart';
import 'package:dio/dio.dart' as dio;
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_dio_logger/talker_dio_logger_interceptor.dart';
import 'package:talker_dio_logger/talker_dio_logger_settings.dart';

/// Single HTTP entry point for the app.
///
/// Transport is **Dio**; the `getData`/`postData`/`putData`/`deleteData` façade
/// keeps returning GetConnect's [Response] so every existing repository and
/// controller compiles and behaves exactly as before — including on a non-2xx,
/// which Dio raises as a [dio.DioException] and the façade converts back into a
/// [Response] with the real status code (repos and controllers branch on
/// `response.statusCode`). The Retrofit services deliberately keep the throwing
/// behaviour, since a typed model must not be built from an error body.
///
/// The same [dio.Dio] instance backs the Retrofit services (see
/// `data/api/services/`), so those share one interceptor chain — one pinning
/// implementation, one crypto path.
///
/// Interceptor order is FIFO for requests **and** responses in Dio, so:
///  1. [AuthHeaderInterceptor] — attaches token/msisdn/deviceId/Api-Key and
///     X-Risk-Signals, which the next interceptor then encrypts.
///  2. `TalkerDioLogger` request logger (debug/profile) — before encryption, so
///     it logs the plaintext request. Ignores responses and errors.
///  3. [PayloadEncryptionInterceptor] — allowlisted endpoints get their query,
///     body and headers encrypted, and their response decrypted.
///  4. `TalkerDioLogger` response logger (debug/profile) — after encryption, so
///     it logs the decrypted response/error. Ignores requests. Two loggers are
///     needed because Dio does not reverse the response chain.
///  5. [AuthResponseInterceptor] — 401/406/409 session handling, on the already
///     decrypted body.
///
/// Level 1 SSL pinning (Android): [createPinnedHttpClient] wires the native pin
/// check into the socket factory. iOS/web keep the default adapter — pinning
/// there is a separate track and this must stay a safe no-op.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class ApiClient extends GetxService {
  final String appBaseUrl;
  final SharedPreferences sharedPreferences;

  final CertificatePinVerifier _pinVerifier = CertificatePinVerifier();

  /// Shared Dio instance — also handed to the Retrofit services in `get_di.dart`.
  late final dio.Dio dioClient;

  ApiClient({required this.appBaseUrl, required this.sharedPreferences}) {
    dioClient = dio.Dio(
      dio.BaseOptions(
        baseUrl: appBaseUrl,
        connectTimeout: const Duration(seconds: 120),
        sendTimeout: const Duration(seconds: 120),
        receiveTimeout: const Duration(seconds: 120),
        contentType: 'application/json; charset=UTF-8'
        // Dio's default validateStatus (2xx only) is kept on purpose so the
        // Retrofit services throw on a non-2xx instead of parsing an error body
        // into a half-empty model. The getData/postData façade below re-absorbs
        // those DioExceptions into a GetConnect [Response] carrying the real
        // status code, which is what its ~100 call sites expect.
      ),
    );

    if (!kIsWeb && Platform.isAndroid) {
      dioClient.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () => createPinnedHttpClient(_pinVerifier),
      );
    }

    dioClient.interceptors.add(
      AuthHeaderInterceptor(sharedPreferences: sharedPreferences),
    );

    const bool logHttp = kDebugMode || kProfileMode;
    const TalkerDioLoggerSettings logSettings = TalkerDioLoggerSettings(
      printRequestHeaders: true,
      printResponseHeaders: false,
      printRequestData: true,
      printResponseData: true,
    );

    if (logHttp) {
      // Before encryption: sees the plaintext request.
      dioClient.interceptors.add(
        TalkerDioLogger(
          settings: logSettings.copyWith(
            hiddenHeaders: const <String>{
              'authorization',
              'api-key',
              'x-risk-signals',
            },
            responseFilter: (_) => false,
            errorFilter: (_) => false,
          ),
        ),
      );
    }

    dioClient.interceptors.add(PayloadEncryptionInterceptor());

    if (logHttp) {
      // After encryption: Dio runs onResponse in registration order too, so
      // only here is the body already decrypted.
      dioClient.interceptors.add(
        TalkerDioLogger(
          settings: logSettings.copyWith(
            requestFilter: (_) => false,
          ),
        ),
      );
    }

    dioClient.interceptors.add(
      AuthResponseInterceptor(sharedPreferences: sharedPreferences),
    );
  }

  @override
  void onClose() {
    dioClient.close(force: true);
    super.onClose();
  }

  Future<Response> getData(
    String uri, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
  }) async {
    try {
      Response response = _toGetResponse(
        await dioClient.get<dynamic>(
          uri,
          queryParameters: query,
          options: _options(contentType: contentType, headers: headers),
        ),
        decoder: decoder,
      );
      response = handleResponse(response);

      return response;
    } on dio.DioException catch (e) {
      return _fromDioException(e, decoder: decoder);
    } catch (e, s) {
      // runtimeType only: e.g. a FormatException message can embed response text.
      Telemetry.nonFatal(e.runtimeType, s, 'ApiClient.getData');
      return _toErrorResponse(e);
    }
  }

  Future<Response> postData(
    String uri,
    dynamic body, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
    Function(double)? uploadProgress,
  }) async {
    try {
      Response response = _toGetResponse(
        await dioClient.post<dynamic>(
          uri,
          data: body,
          queryParameters: query,
          options: _options(contentType: contentType, headers: headers),
          onSendProgress: _progress(uploadProgress),
        ),
        decoder: decoder,
      );
      response = handleResponse(response);

      return response;
    } on dio.DioException catch (e) {
      return _fromDioException(e, decoder: decoder);
    } catch (e, s) {
      // runtimeType only: e.g. a FormatException message can embed response text.
      Telemetry.nonFatal(e.runtimeType, s, 'ApiClient.postData');
      return _toErrorResponse(e);
    }
  }

  Future<Response> putData(
    String uri,
    dynamic body, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
    Function(double)? uploadProgress,
  }) async {
    try {
      Response response = _toGetResponse(
        await dioClient.put<dynamic>(
          uri,
          data: body,
          queryParameters: query,
          options: _options(contentType: contentType, headers: headers),
          onSendProgress: _progress(uploadProgress),
        ),
        decoder: decoder,
      );
      response = handleResponse(response);

      return response;
    } on dio.DioException catch (e) {
      return _fromDioException(e, decoder: decoder);
    } catch (e, s) {
      // runtimeType only: e.g. a FormatException message can embed response text.
      Telemetry.nonFatal(e.runtimeType, s, 'ApiClient.putData');
      return _toErrorResponse(e);
    }
  }

  Future<Response> deleteData(
    String uri, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
  }) async {
    try {
      Response response = _toGetResponse(
        await dioClient.delete<dynamic>(
          uri,
          queryParameters: query,
          options: _options(contentType: contentType, headers: headers),
        ),
        decoder: decoder,
      );
      response = handleResponse(response);

      return response;
    } on dio.DioException catch (e) {
      return _fromDioException(e, decoder: decoder);
    } catch (e, s) {
      // runtimeType only: e.g. a FormatException message can embed response text.
      Telemetry.nonFatal(e.runtimeType, s, 'ApiClient.deleteData');
      return _toErrorResponse(e);
    }
  }

  Response handleResponse(Response response) {
    Response response0 = response;
    if (response0.hasError &&
        response0.body != null &&
        response0.body is! String) {
      if (response0.body.toString().startsWith('{errors: [{code:')) {
        ErrorResponse errorResponse = ErrorResponse.fromJson(response0.body);
        response0 = Response(
          statusCode: response0.statusCode,
          body: response0.body,
          statusText: errorResponse.errors![0].message,
        );
      } else if (response0.body.toString().startsWith('{message')) {
        response0 = Response(
          statusCode: response0.statusCode,
          body: response0.body,
          statusText: response0.body['message'],
        );
      }
    } else if (response0.hasError && response0.body == null) {
      // A null-body API error may mean the connection dropped — re-probe so the
      // no-internet gate surfaces if we are genuinely offline. Backend-down is
      // not "no internet", so this only triggers a probe; it never forces it.
      if (Get.isRegistered<ConnectivityGateService>()) {
        Get.find<ConnectivityGateService>().updateInternetConnection();
      }

      response0 = Response(statusCode: 0, statusText: 'Something went wrong.');
    }
    return response0;
  }

  dio.Options _options({String? contentType, Map<String, String>? headers}) {
    return dio.Options(
      contentType: contentType,
      headers: headers == null ? null : Map<String, dynamic>.of(headers),
    );
  }

  dio.ProgressCallback? _progress(Function(double)? uploadProgress) {
    if (uploadProgress == null) return null;
    return (int count, int total) {
      if (total > 0) uploadProgress(count / total * 100);
    };
  }

  /// Wraps a Dio response in GetConnect's [Response] so the ~100 existing call
  /// sites keep working unchanged. [decoder] is applied to the decoded body, the
  /// same contract GetConnect's `decoder` had.
  Response _toGetResponse(
    dio.Response<dynamic> response, {
    Function(dynamic)? decoder,
  }) {
    final dynamic data = response.data;
    return Response<dynamic>(
      statusCode: response.statusCode,
      statusText: response.statusMessage,
      headers: response.headers.map
          .map((key, value) => MapEntry(key, value.join(','))),
      body: decoder == null ? data : decoder(data),
      bodyString: data is String ? data : data?.toString(),
    );
  }

  /// A [dio.DioException] that carries a server response (any non-2xx) becomes a
  /// normal [Response] with that status code — the shape GetConnect produced and
  /// every existing call site branches on. Without a response it is a genuine
  /// transport failure and falls through to [_toErrorResponse].
  Response _fromDioException(
    dio.DioException e, {
    Function(dynamic)? decoder,
  }) {
    final dio.Response<dynamic>? response = e.response;
    if (response == null) return _toErrorResponse(e);
    return handleResponse(_toGetResponse(response, decoder: decoder));
  }

  /// Transport-level failure (timeout, TLS/pin rejection, fail-closed encryption).
  /// Mirrors the previous `catch` block: statusCode 1 with the error text, so
  /// existing error handling in repos/controllers is untouched.
  Response _toErrorResponse(Object error) {
    final String message = error is dio.DioException
        ? (error.message ?? error.error?.toString() ?? error.toString())
        : error.toString();
    if (kDebugMode) {
      print('====> ApiClient request failed: $message');
    }
    return Response(statusCode: 1, statusText: message);
  }
}
