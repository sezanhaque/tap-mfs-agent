import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/receipt_kit/core/receipt/receipt.dart';
import 'package:agentapp/src/core/receipt/data/models/receipt_details_response_data_model.dart';
import 'package:agentapp/src/core/receipt/data/receipt_repository_impl.dart';
import 'package:agentapp/src/core/receipt/data/sources/receipt_details_api_service.dart';
import 'package:agentapp/src/core/receipt/domain/receipt_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeService implements ReceiptDetailsApiService {
  _FakeService(this._answer);

  final Future<ReceiptDetailsResponseDataModel> Function() _answer;

  @override
  Future<ReceiptDetailsResponseDataModel> getReceiptData(
    Map<String, dynamic> extras,
  ) => _answer();
}

const _request = ReceiptRequest(transactionId: 'X1', transactionType: 'DPDCPR');

Future<ApiResult<ReceiptData>> _load(
  Future<ReceiptDetailsResponseDataModel> Function() answer,
) => ReceiptRepositoryImpl(_FakeService(answer)).load(_request);

ApiFailure<ReceiptData> _failure(ApiResult<ReceiptData> r) {
  expect(r, isA<ApiFailure<ReceiptData>>());
  return r as ApiFailure<ReceiptData>;
}

void main() {
  test('is a ReceiptRepository', () {
    expect(
      ReceiptRepositoryImpl(_FakeService(() async => throw StateError('x'))),
      isA<ReceiptRepository>(),
    );
  });

  test('success returns the mapped ReceiptData', () async {
    final result = await _load(
      () async => ReceiptDetailsResponseDataModel.fromJson({
        'responseType': 'success',
        'responseCode': '000',
        'billingData': [
          {
            'title': 'Payment',
            'billDetails': [
              {'label': 'Id', 'value': 'X1'},
            ],
          },
        ],
      }),
    );

    final data = (result as ApiSuccess<ReceiptData>).data;
    expect(data.sections.single.title, 'Payment');
    expect(data.sections.single.rows.single.value, 'X1');
  });

  for (final code in ['501', '101']) {
    test('error code $code returns responseMessage', () async {
      final result = await _load(
        () async => ReceiptDetailsResponseDataModel.fromJson({
          'responseCode': code,
          'responseMessage': 'Transaction not found',
        }),
      );

      expect(_failure(result).message, 'Transaction not found');
    });
  }

  test('ERROR type without a message returns data_not_found', () async {
    final result = await _load(
      () async =>
          ReceiptDetailsResponseDataModel.fromJson({'responseType': 'ERROR'}),
    );

    expect(_failure(result).message, 'data_not_found');
  });

  test('no sections returns data_not_found', () async {
    final result = await _load(
      () async => ReceiptDetailsResponseDataModel.fromJson({
        'responseType': 'success',
        'responseCode': '000',
        'billingData': [],
      }),
    );

    expect(_failure(result).message, 'data_not_found');
  });

  test('DioException returns the server message and status code', () async {
    final ro = RequestOptions(path: '/receipt_download');
    final result = await _load(
      () async => throw DioException(
        requestOptions: ro,
        response: Response(
          requestOptions: ro,
          statusCode: 500,
          data: {'message': 'Server busy'},
        ),
      ),
    );

    final failure = _failure(result);
    expect(failure.message, 'Server busy');
    expect(failure.statusCode, 500);
  });

  test('any other exception returns something_went_wrong', () async {
    final result = await _load(() async => throw StateError('boom'));

    final failure = _failure(result);
    expect(failure.message, 'something_went_wrong');
    expect(failure.statusCode, isNull);
  });
}
