/// Marker for a typed model whose fields become an encrypted GET query string.
///
/// The Dart analog of the Customer App's `security/net/EncryptedQueryPayload`
/// interface. Where Kotlin passes the live model to the OkHttp interceptor via
/// Retrofit `@Tag`, here it travels in Dio's `RequestOptions.extra` — declared on
/// the Retrofit service as `@Extras() Map<String, dynamic> extras` and keyed by
/// [kEncryptedQueryExtra]. Dio builds the final URI lazily at the adapter stage,
/// i.e. AFTER the interceptor chain, so the object arrives intact and JSON types
/// survive: `isEkycCompleted: true` stays a JSON boolean instead of the string
/// `"true"`.
///
/// On an allowlisted GET carrying such a payload,
/// `interceptors/payload_encryption_interceptor.dart` serializes the model with
/// [toJson], AES-encrypts it through the same `EncryptionInterceptor` +
/// `PayloadCrypto` path as the body, drops all plaintext query params and sets a
/// single `?data=<encrypted>`.
///
/// Implementations should be `@JsonSerializable()` models whose keys match the
/// server contract exactly — the middleware decrypts `data` and parses it as a
/// JSON object.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
abstract class EncryptedQueryPayload {
  Map<String, dynamic> toJson();
}

/// `RequestOptions.extra` key under which a [EncryptedQueryPayload] travels.
/// The interceptor looks for exactly this key; a request without it is left
/// alone (the Dart equivalent of `request.tag(EncryptedQueryPayload::class.java)`
/// returning null).
const String kEncryptedQueryExtra = 'encryptedQueryPayload';
