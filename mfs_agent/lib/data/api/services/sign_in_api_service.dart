import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../util/app_constants.dart';
import '../../model/response/user_presence_response.dart';

part 'sign_in_api_service.g.dart';

/// Sign-in endpoints whose query params travel encrypted.
///
/// The Flutter analog of the Customer App's `AuthService`: params are passed as a
/// typed `EncryptedQueryPayload` in `@Extras()` (Dio's `RequestOptions.extra` —
/// the `@Tag` equivalent), NOT as `@Query`, so the live object reaches
/// `PayloadEncryptionInterceptor` before Dio builds the URL. The interceptor
/// serializes + encrypts it into a single `?data=` param, or writes the params
/// out as plaintext when the endpoint is not allowlisted / encryption is off.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@RestApi()
abstract class SignInApiService {
  factory SignInApiService(Dio dio, {String? baseUrl}) = _SignInApiService;

  /// @param extras `{kEncryptedQueryExtra: UserPresenceRequestParam(...)}`
  @GET(AppConstants.USER_PRESENCE)
  Future<UserPresenceResponse> getUserPresence(
    @Extras() Map<String, dynamic> extras,
  );
}
