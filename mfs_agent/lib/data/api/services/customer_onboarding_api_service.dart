import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../util/app_constants.dart';
import '../../model/response/user_registration_status_response.dart';

part 'customer_onboarding_api_service.g.dart';

/// Customer-onboarding endpoints whose query params travel encrypted.
/// See `SignInApiService` for how `@Extras()` replaces the Kotlin `@Tag`.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@RestApi()
abstract class CustomerOnboardingApiService {
  factory CustomerOnboardingApiService(Dio dio, {String? baseUrl}) =
      _CustomerOnboardingApiService;

  /// @param extras `{kEncryptedQueryExtra: UserRegistrationStatusRequestParam(...)}`
  @GET(AppConstants.USER_REGISTRATION_STATUS)
  Future<UserRegistrationStatusResponse> getUserRegistrationStatus(
    @Extras() Map<String, dynamic> extras,
  );
}
