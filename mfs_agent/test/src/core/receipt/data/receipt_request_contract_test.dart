import 'dart:convert';
import 'dart:typed_data';

import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/api/encrypted_query_payload.dart';
import 'package:agentapp/src/core/receipt/data/sources/receipt_details_api_service.dart';
import 'package:agentapp/data/repository/receipt_details_repo.dart';
import 'package:agentapp/src/core/receipt/data/models/receipt_details_response_data_model.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockPrefs extends Mock implements SharedPreferences {}

/// Hand-written fake: captures the `extras` the repo hands to Retrofit.
class _CapturingService implements ReceiptDetailsApiService {
  Map<String, dynamic>? extras;

  @override
  Future<ReceiptDetailsResponseDataModel> getReceiptData(
    Map<String, dynamic> extras,
  ) async {
    this.extras = extras;
    return ReceiptDetailsResponseDataModel.fromJson({'responseCode': '000'});
  }
}

/// Records the request Dio would send instead of touching the network.
class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? seen;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen = options;
    return ResponseBody.fromString(
      jsonEncode({'responseCode': '000'}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Payload implements EncryptedQueryPayload {
  @override
  Map<String, dynamic> toJson() => {};
}

void main() {
  const id = 'DPDCR197E79O656';
  const type = 'DPDCPR';

  test('repo hands the exact encrypted-query payload to the service', () async {
    final service = _CapturingService();
    final repo = ReceiptDetailsRepo(
      apiClient: _MockApiClient(),
      receiptDetailsApiService: service,
      sharedPreferences: _MockPrefs(),
    );

    await repo.getReceiptData(transactionId: id, transactionType: type);

    final payload =
        service.extras![kEncryptedQueryExtra] as EncryptedQueryPayload;
    expect(
      jsonEncode(payload.toJson()),
      '{"transactionId":"DPDCR197E79O656","transactionType":"DPDCPR"}',
    );
    expect(service.extras!.keys, [kEncryptedQueryExtra]);
  });

  test('path constant is /receipt_download', () {
    expect(AppConstants.RECEIPT_DOWNLOAD, '/receipt_download');
  });

  test('generated Retrofit call is a GET to /receipt_download', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'))
      ..httpClientAdapter = adapter;

    await ReceiptDetailsApiService(
      dio,
    ).getReceiptData({kEncryptedQueryExtra: _Payload()});

    expect(adapter.seen!.method, 'GET');
    expect(adapter.seen!.path, '/receipt_download');
    expect(adapter.seen!.extra[kEncryptedQueryExtra], isA<_Payload>());
  });
}
