import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:agentapp/src/core/receipt/data/models/receipt_details_response_data_model.dart';
import 'package:agentapp/util/app_constants.dart';

part 'receipt_details_api_service.g.dart';

/// Receipt endpoints whose query params travel encrypted. The response reuses the
/// existing hand-written [ReceiptDetailsResponseDataModel] (it already exposes a
/// `fromJson`, which is all Retrofit needs).
/// See `SignInApiService` for how `@Extras()` replaces the Kotlin `@Tag`.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@RestApi()
abstract class ReceiptDetailsApiService {
  factory ReceiptDetailsApiService(Dio dio, {String? baseUrl}) =
      _ReceiptDetailsApiService;

  /// @param extras `{kEncryptedQueryExtra: ReceiptDownloadRequestParam(...)}`
  @GET(AppConstants.RECEIPT_DOWNLOAD)
  Future<ReceiptDetailsResponseDataModel> getReceiptData(
    @Extras() Map<String, dynamic> extras,
  );
}
