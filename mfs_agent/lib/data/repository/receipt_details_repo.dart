// ignore_for_file: non_constant_identifier_names

import 'dart:developer';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/api/encrypted_query_payload.dart';
import 'package:agentapp/src/core/receipt/data/sources/receipt_details_api_service.dart';
import 'package:agentapp/src/core/receipt/data/models/receipt_download_request_param.dart';
import 'package:agentapp/src/core/receipt/data/models/receipt_details_response_data_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReceiptDetailsRepo {
  final ApiClient apiClient;
  final ReceiptDetailsApiService receiptDetailsApiService;
  final SharedPreferences sharedPreferences;
  static const String TAG = "ReceiptDetailsRepo";

  ReceiptDetailsRepo({
    required this.apiClient,
    required this.receiptDetailsApiService,
    required this.sharedPreferences,
  });

  /// Get Receipt data.
  ///
  /// Params travel as a typed [ReceiptDownloadRequestParam] in `@Extras()`, so
  /// `PayloadEncryptionInterceptor` can encrypt them into a single `?data=` param
  /// on allowlisted endpoints. The msisdn/Authorization headers are attached by
  /// `AuthHeaderInterceptor`.
  ///
  /// Throws [DioException] on a non-2xx / transport failure.
  Future<ReceiptDetailsResponseDataModel> getReceiptData({
    required String transactionId,
    required String transactionType,
  }) async {
    log(
      "##### Getting receipt data ##### \ntransactionId: $transactionId \ntransactionType: $transactionType",
      name: TAG,
    );

    return await receiptDetailsApiService.getReceiptData({
      kEncryptedQueryExtra: ReceiptDownloadRequestParam(
        transactionId: transactionId,
        transactionType: transactionType,
      ),
    });
  }
}
