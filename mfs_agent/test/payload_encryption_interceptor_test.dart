import 'dart:convert';

import 'package:agentapp/data/api/encrypted_query_payload.dart';
import 'package:agentapp/data/api/encryption_interceptor.dart';
import 'package:agentapp/data/api/interceptors/payload_encryption_interceptor.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests for the Dio wiring of the payload encryption — the GET-query path in
/// particular, which is the Flutter counterpart of the Customer App's
/// `@Tag` + `EncryptionInterceptor` behaviour.
///
/// Driven through a real [Dio] with a capturing [HttpClientAdapter], so the
/// assertions see exactly what would have gone on the wire (final URI, headers,
/// body) after the whole interceptor chain — including Dio's own query encoding,
/// which is what makes standard Base64 safe in a query param.
///
/// The `secure_transport` MethodChannel is mocked with a reversible fake
/// (base64); the real AES/offset chain is covered on-device by the Kotlin
/// instrumented `PayloadCryptoTest` (Known-Answer Test).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel =
      MethodChannel('${AppConstants.APP_PACKAGE_NAME}/secure_transport');

  bool cryptoUnavailable = false;

  setUp(() {
    cryptoUnavailable = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      if (cryptoUnavailable) {
        throw PlatformException(
          code: 'SECURE_TRANSPORT_ERROR',
          message: 'native lib not loaded',
        );
      }
      switch (call.method) {
        case 'encryptPayload':
          return base64Encode(call.arguments['plaintext'] as Uint8List);
        case 'decryptPayload':
          return Uint8List.fromList(
              base64Decode(call.arguments['blob'] as String));
        default:
          throw MissingPluginException();
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  /// Captures the [RequestOptions] the adapter is handed (i.e. post-interceptor)
  /// and replies with [responseBody].
  late _CapturingAdapter adapter;

  Dio buildDio({
    required bool platformSupported,
    Set<String> allowlist = const {'user_presence'},
    String responseBody = '{"status":"OK"}',
    int statusCode = 200,
  }) {
    adapter = _CapturingAdapter(body: responseBody, statusCode: statusCode);
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://mw.tapbd.test/agent_mw'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        PayloadEncryptionInterceptor(
          encryption: EncryptionInterceptor(endpointAllowlist: allowlist),
          platformSupported: platformSupported,
        ),
      );
    return dio;
  }

  Future<Response<dynamic>> getWithPayload(
    Dio dio,
    EncryptedQueryPayload payload, {
    String path = '/user_presence',
  }) {
    return dio.get<dynamic>(
      path,
      options: Options(extra: {kEncryptedQueryExtra: payload}),
    );
  }

  group('GET query encryption', () {
    test('allowlisted GET sends exactly one encrypted data param', () async {
      final Dio dio = buildDio(platformSupported: true);

      await getWithPayload(
        dio,
        const _TestQueryPayload(
          userNumber: '8801700000000',
          isEkycCompleted: true,
        ),
      );

      final RequestOptions sent = adapter.captured!;
      expect(sent.queryParameters.keys, ['data']);

      // Plaintext params are gone from the final URI, and the Base64 is
      // percent-encoded so the middleware recovers the exact blob.
      final String query = sent.uri.query;
      expect(query, startsWith('data='));
      expect(query, isNot(contains('userNumber')));
      expect(query, isNot(contains('isEkycCompleted')));
      expect(sent.uri.queryParameters['data'],
          sent.queryParameters['data'] as String);
    });

    test('JSON types survive: a bool stays a bool, not "true"', () async {
      final Dio dio = buildDio(platformSupported: true);

      await getWithPayload(
        dio,
        const _TestQueryPayload(
          userNumber: '8801700000000',
          isEkycCompleted: true,
        ),
      );

      // The fake channel is base64, so the plaintext JSON is recoverable.
      final String plaintext = utf8.decode(
        base64Decode(adapter.captured!.queryParameters['data'] as String),
      );
      expect(plaintext, contains('"isEkycCompleted":true'));
      expect(plaintext, isNot(contains('"true"')));
      expect(jsonDecode(plaintext)['isEkycCompleted'], isA<bool>());
    });

    test('non-allowlisted GET falls back to plaintext params', () async {
      final Dio dio = buildDio(
        platformSupported: true,
        allowlist: const {'some_other_endpoint'},
      );

      await getWithPayload(
        dio,
        const _TestQueryPayload(
          userNumber: '8801700000000',
          isEkycCompleted: false,
        ),
      );

      final RequestOptions sent = adapter.captured!;
      expect(sent.queryParameters['userNumber'], '8801700000000');
      expect(sent.queryParameters.containsKey('data'), isFalse);
      expect(sent.uri.query, contains('userNumber=8801700000000'));
    });

    test('unsupported platform falls back to plaintext params', () async {
      final Dio dio = buildDio(platformSupported: false);

      await getWithPayload(
        dio,
        const _TestQueryPayload(
          userNumber: '8801700000000',
          isEkycCompleted: false,
        ),
      );

      expect(adapter.captured!.queryParameters['userNumber'], '8801700000000');
      expect(adapter.captured!.queryParameters.containsKey('data'), isFalse);
    });

    test('fail-closed: crypto failure aborts before the request is sent',
        () async {
      final Dio dio = buildDio(platformSupported: true);
      cryptoUnavailable = true;

      await expectLater(
        getWithPayload(
          dio,
          const _TestQueryPayload(
            userNumber: '8801700000000',
            isEkycCompleted: true,
          ),
        ),
        throwsA(isA<DioException>()),
      );

      expect(
        adapter.captured,
        isNull,
        reason: 'nothing may reach the transport when encryption fails',
      );
    });
  });

  group('body and headers', () {
    test('allowlisted POST body becomes a {"data":...} envelope', () async {
      final Dio dio = buildDio(platformSupported: true);

      await dio.post<dynamic>('/user_presence', data: {'amount': 100});

      final Map<String, dynamic> envelope =
          jsonDecode(adapter.capturedBody!) as Map<String, dynamic>;
      expect(envelope.keys, ['data']);
      expect(
        utf8.decode(base64Decode(envelope['data'] as String)),
        '{"amount":100}',
      );
    });

    test('allowlisted request encrypts allowlisted header values only',
        () async {
      final Dio dio = buildDio(platformSupported: true);

      await dio.get<dynamic>(
        '/user_presence',
        options: Options(headers: {
          'Authorization': 'Bearer abc.def',
          'msisdn': '01700000000',
          'Accept-Language': 'en',
        }),
      );

      final Map<String, dynamic> headers = adapter.captured!.headers;
      expect(
        utf8.decode(base64Decode(headers['msisdn'] as String)),
        '01700000000',
      );
      // Authorization is excluded from encryption (a8f1dd4).
      expect(headers['Authorization'], 'Bearer abc.def');
      expect(headers['Accept-Language'], 'en');
    });

    test('non-allowlisted request is fully untouched', () async {
      final Dio dio = buildDio(
        platformSupported: true,
        allowlist: const {'some_other_endpoint'},
      );

      await dio.post<dynamic>(
        '/p2p',
        data: {'amount': 100},
        options: Options(headers: {'Authorization': 'Bearer abc.def'}),
      );

      expect(adapter.capturedBody, '{"amount":100}');
      expect(adapter.captured!.headers['Authorization'], 'Bearer abc.def');
    });
  });

  group('response decryption', () {
    test('an envelope response is decrypted and decoded', () async {
      final String envelope =
          '{"data":"${base64Encode(utf8.encode('{"userStatus":"PRESENT"}'))}"}';
      final Dio dio =
          buildDio(platformSupported: true, responseBody: envelope);

      final Response<dynamic> response = await dio.get<dynamic>(
        '/user_presence',
      );

      expect(response.data, {'userStatus': 'PRESENT'});
    });

    test('a non-envelope response passes through without throwing', () async {
      final Dio dio = buildDio(
        platformSupported: true,
        responseBody: '<html>Bad Gateway</html>',
      );

      final Response<dynamic> response =
          await dio.get<dynamic>('/user_presence');

      expect(response.data, '<html>Bad Gateway</html>');
    });
  });
}

/// Stands in for a real [EncryptedQueryPayload] model, with a bool field so the
/// type-preservation guarantee can be asserted.
class _TestQueryPayload implements EncryptedQueryPayload {
  const _TestQueryPayload({
    required this.userNumber,
    required this.isEkycCompleted,
  });

  final String userNumber;
  final bool isEkycCompleted;

  @override
  Map<String, dynamic> toJson() => {
        'userNumber': userNumber,
        'isEkycCompleted': isEkycCompleted,
      };
}

/// Captures what the interceptor chain produced instead of hitting the network.
class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter({required this.body, required this.statusCode});

  final String body;
  final int statusCode;

  RequestOptions? captured;
  String? capturedBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured = options;
    if (requestStream != null) {
      final List<int> bytes = [];
      await for (final Uint8List chunk in requestStream) {
        bytes.addAll(chunk);
      }
      capturedBody = utf8.decode(bytes);
    }
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
