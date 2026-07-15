import 'dart:convert';

import 'package:agentapp/data/api/encryption_interceptor.dart';
import 'package:agentapp/data/security/payload_crypto.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Unit tests for [EncryptionInterceptor] — mirrors the coverage points of the
/// Customer App's instrumented `EncryptionInterceptorTest`: `{"data":...}`
/// envelope shape both directions, header encryption (allowlisted only),
/// endpoint-allowlist gating, and the guarantee that non-envelope responses
/// (error pages, empty bodies, plain JSON) pass through without throwing.
///
/// The `secure_transport` MethodChannel is mocked with a reversible fake
/// (base64) — the real AES/offset chain is covered on-device by the Kotlin
/// instrumented `PayloadCryptoTest` (Known-Answer Test).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel =
      MethodChannel('${AppConstants.APP_PACKAGE_NAME}/secure_transport');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      switch (call.method) {
        case 'encryptPayload':
          final Uint8List plaintext = call.arguments['plaintext'] as Uint8List;
          return base64Encode(plaintext);
        case 'decryptPayload':
          final String blob = call.arguments['blob'] as String;
          // Throws FormatException on non-base64 input — surfaces to the
          // caller as a PlatformException, like a real garbled blob would.
          return Uint8List.fromList(base64Decode(blob));
        default:
          throw MissingPluginException();
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  EncryptionInterceptor interceptor({Set<String>? endpointAllowlist}) =>
      EncryptionInterceptor(
        crypto: PayloadCrypto(),
        endpointAllowlist: endpointAllowlist ?? const {'login'},
      );

  group('endpoint allowlist gating', () {
    test('matching path suffix is encrypted', () {
      final i = interceptor();
      expect(i.shouldEncrypt(Uri.parse('https://x/api_middleware/login')), isTrue);
      expect(
        i.shouldEncrypt(Uri.parse('https://x/api_middleware/login/')),
        isTrue,
        reason: 'trailing slash must not defeat the suffix match',
      );
    });

    test('query string is excluded from the match', () {
      final i = interceptor(endpointAllowlist: const {'checkUser'});
      expect(
        i.shouldEncrypt(Uri.parse('https://x/mw/checkUser?msisdn=01700000000')),
        isTrue,
      );
    });

    test('non-matching path is fully untouched', () {
      final i = interceptor();
      expect(i.shouldEncrypt(Uri.parse('https://x/api_middleware/p2p')), isFalse);
      expect(
        i.shouldEncrypt(Uri.parse('https://x/mw/mylogin')),
        isFalse,
        reason: 'suffix match is on the whole path segment, not a substring',
      );
    });

    test('empty allowlist encrypts every endpoint', () {
      final i = interceptor(endpointAllowlist: const {});
      expect(i.shouldEncrypt(Uri.parse('https://x/anything/at/all')), isTrue);
    });
  });

  group('outbound body', () {
    test('is a {"data":...} envelope decryptable to the original', () async {
      const String originalJson = '{"amount":100,"pin":"1234"}';
      final Uint8List envelopeBytes = await interceptor()
          .encryptBody(Uint8List.fromList(utf8.encode(originalJson)));

      final String sent = utf8.decode(envelopeBytes);
      expect(sent, startsWith('{"data":"'));

      final Map<String, dynamic> envelope =
          jsonDecode(sent) as Map<String, dynamic>;
      // Exact envelope shape: a single "data" field carrying the ciphertext
      expect(envelope.keys, ['data']);
      // Ciphertext on the wire, original recoverable
      expect(envelope['data'], isNot(originalJson));
      expect(
        utf8.decode(base64Decode(envelope['data'] as String)),
        originalJson,
      );
    });
  });

  group('header encryption', () {
    test('allowlisted headers are encrypted, others untouched', () async {
      const String jwt = 'Bearer abc.def.ghi';
      const String msisdn = '01700000000';

      final Map<String, String> out =
          await interceptor().encryptHeaderValues(const {
        'Authorization': jwt,
        'msisdn': msisdn,
        'Accept-Language': 'en',
      });

      // Encrypted headers still present…
      expect(out['Authorization'], isNotNull);
      expect(out['msisdn'], isNotNull);
      // …but as ciphertext that decrypts back to the original values
      expect(out['Authorization'], isNot(jwt));
      expect(out['msisdn'], isNot(msisdn));
      expect(utf8.decode(base64Decode(out['Authorization']!)), jwt);
      expect(utf8.decode(base64Decode(out['msisdn']!)), msisdn);
      // Non-allowlisted header stays plaintext
      expect(out['Accept-Language'], 'en');
    });

    test('lookup is case-insensitive, casing preserved', () async {
      final Map<String, String> out =
          await interceptor().encryptHeaderValues(const {'authorization': 'tok'});
      expect(out.keys, ['authorization']);
      expect(utf8.decode(base64Decode(out['authorization']!)), 'tok');
    });
  });

  group('response decryption', () {
    test('a {"data":...} envelope is transparently decrypted', () async {
      const String serverJson = '{"status":"SUCCESS","balance":42}';
      final String envelope =
          '{"data":"${base64Encode(utf8.encode(serverJson))}"}';

      expect(await interceptor().decryptResponseBody(envelope), serverJson);
    });

    test('non-envelope responses pass through without throwing', () async {
      final i = interceptor();
      // HTML error page
      expect(
        await i.decryptResponseBody('<html>Bad Gateway</html>'),
        '<html>Bad Gateway</html>',
      );
      // Empty body
      expect(await i.decryptResponseBody(''), '');
      // Plain (non-envelope) JSON — e.g. server-side flag still off
      expect(
        await i.decryptResponseBody('{"status":"OK"}'),
        '{"status":"OK"}',
      );
      // Plain JSON with a coincidental non-ciphertext "data" field — decrypt
      // fails, raw body must fall through unchanged
      expect(
        await i.decryptResponseBody('{"data":"hello"}'),
        '{"data":"hello"}',
      );
    });
  });
}
