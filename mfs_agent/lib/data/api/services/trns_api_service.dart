import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../util/app_constants.dart';
import '../../model/response/dso_number_response.dart';
import '../../model/response/nid_charge_response.dart';
import '../../model/response/user_type_response.dart';

part 'trns_api_service.g.dart';

/// Transaction endpoints whose query params travel encrypted.
/// See `SignInApiService` for how `@Extras()` replaces the Kotlin `@Tag`.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@RestApi()
abstract class TrnsApiService {
  factory TrnsApiService(Dio dio, {String? baseUrl}) = _TrnsApiService;

  /// @param extras `{kEncryptedQueryExtra: UserTypeRequestParam(...)}`
  @GET(AppConstants.USER_TYPE)
  Future<UserTypeResponse> getUserType(@Extras() Map<String, dynamic> extras);

  /// @param extras `{kEncryptedQueryExtra: NidChargeRequestParam(...)}`
  @GET(AppConstants.NID_FEE_CHARGES)
  Future<NidChargeResponse> getNidCharges(@Extras() Map<String, dynamic> extras);

  /// @param extras `{kEncryptedQueryExtra: DsoNumberRequestParam(...)}`
  @GET(AppConstants.DSO_NUMBER)
  Future<DsoNumberResponse> getDsoNumber(@Extras() Map<String, dynamic> extras);
}
