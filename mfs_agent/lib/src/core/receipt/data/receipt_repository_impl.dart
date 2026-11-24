import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/data/api/encrypted_query_payload.dart';
import 'package:agentapp/helper/app_utlis.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:agentapp/src/core/receipt/data/models/receipt_download_request_param.dart';
import 'package:agentapp/src/core/receipt/data/receipt_mapper.dart';
import 'package:agentapp/src/core/receipt/data/sources/receipt_details_api_service.dart';
import 'package:agentapp/src/core/receipt/domain/receipt_repository.dart';
import 'package:dio/dio.dart' show DioException;
import 'package:get/get.dart';

class ReceiptRepositoryImpl implements ReceiptRepository {
  const ReceiptRepositoryImpl(this._service);

  final ReceiptDetailsApiService _service;

  /// Params travel as a typed [ReceiptDownloadRequestParam] in `@Extras()`, so
  /// `PayloadEncryptionInterceptor` encrypts them into a single `?data=` param.
  @override
  Future<ApiResult<ReceiptData>> load(ReceiptRequest request) async {
    try {
      final model = await _service.getReceiptData({
        kEncryptedQueryExtra: ReceiptDownloadRequestParam(
          transactionId: request.transactionId,
          transactionType: request.transactionType,
        ),
      });
      if (isReceiptErrorResponse(model)) {
        return ApiFailure(
          message: model.responseMessage ?? 'data_not_found'.tr,
        );
      }
      final data = toReceiptData(model);
      return data.sections.isEmpty
          ? ApiFailure(message: 'data_not_found'.tr)
          : ApiSuccess(data);
    } on DioException catch (e) {
      // Non-2xx arrives as an exception; surface the server message.
      final dynamic body = e.response?.data;
      final status = e.response?.statusCode;
      return ApiFailure(
        message: getResponseMessage(
          Response<dynamic>(
            statusCode: status,
            body: body is Map ? body : null,
            statusText: e.response?.statusMessage,
          ),
        ),
        statusCode: status,
      );
    } catch (_) {
      return ApiFailure(message: 'something_went_wrong'.tr);
    }
  }
}
