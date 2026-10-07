import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../models/force_update/force_update_config_response.dart';
import '../../../util/app_constants.dart';

part 'app_config_api_service.g.dart';

/// App-level config endpoints, called before the user is signed in.
///
/// `get-service-config` drives the force update / maintenance gate on splash.
/// The Flutter analog of the Customer App's
/// `AuthService.getForceUpdateInfoWithConfig`.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@RestApi()
abstract class AppConfigApiService {
  factory AppConfigApiService(Dio dio, {String? baseUrl}) =
      _AppConfigApiService;

  @GET(AppConstants.GET_FORCE_UPDATE_CONFIG)
  Future<ForceUpdateConfigResponse> getForceUpdateConfig();
}
