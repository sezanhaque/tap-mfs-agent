import 'package:agentapp/data/api/api_client.dart';
import 'package:agentapp/data/api/api_result.dart';
import 'package:agentapp/src/features/statement/data/repositories/statement_repository_impl.dart';
import 'package:agentapp/src/features/statement/domain/entities/statement_item.dart';
import 'package:agentapp/src/features/statement/domain/repositories/statement_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get_connect/http/src/response/response.dart';

class _FakeApi extends Fake implements ApiClient {
  _FakeApi(this.response);

  final Response<dynamic> response;
  String? uri;
  dynamic body;
  Map<String, String>? headers;

  @override
  Future<Response<dynamic>> postData(
    String uri,
    dynamic body, {
    Map<String, dynamic>? query,
    String? contentType,
    Map<String, String>? headers,
    Function(dynamic)? decoder,
    Function(double)? uploadProgress,
  }) async {
    this.uri = uri;
    this.body = body;
    this.headers = headers;
    return response;
  }
}

Map<String, dynamic> _row(String code, [Map<String, dynamic>? over]) => {
  'transactionType': 'CASHOUT',
  'amount': 10,
  'transactionDate': '2024-03-15T12:00:00',
  'txCode': code,
  'senderNumber': 8801711111111,
  'receiverNumber': '8801822222222',
  'senderName': 'S',
  'receiverName': 'R',
  'actionType': 'DEBIT',
  ...?over,
};

Future<ApiResult<List<StatementItem>>> _load(
  Response<dynamic> response, {
  bool Function(String)? isListed,
  _FakeApi? api,
}) => StatementRepositoryImpl(
  api ?? _FakeApi(response),
  isListed: isListed ?? (_) => false,
).getMiniStatement();

List<StatementItem> _ok(ApiResult<List<StatementItem>> r) {
  expect(r, isA<ApiSuccess<List<StatementItem>>>());
  return (r as ApiSuccess<List<StatementItem>>).data;
}

ApiFailure<List<StatementItem>> _fail(ApiResult<List<StatementItem>> r) {
  expect(r, isA<ApiFailure<List<StatementItem>>>());
  return r as ApiFailure<List<StatementItem>>;
}

void main() {
  test('is a StatementRepository', () {
    expect(
      StatementRepositoryImpl(
        _FakeApi(const Response(statusCode: 200)),
        isListed: (_) => false,
      ),
      isA<StatementRepository>(),
    );
  });

  test(
    'posts an empty body to /mini_statement with no manual headers',
    () async {
      final api = _FakeApi(
        const Response(statusCode: 200, body: {'statement': []}),
      );
      await _load(api.response, api: api);
      expect(api.uri, '/mini_statement');
      expect(api.body, <String, dynamic>{});
      expect(api.headers, isNull);
    },
  );

  test('maps rows in server order', () async {
    final items = _ok(
      await _load(
        Response(
          statusCode: 200,
          body: {
            'statement': [_row('B'), _row('A'), _row('C')],
          },
        ),
      ),
    );
    expect(items.map((i) => i.txCode), ['B', 'A', 'C']);
    expect(items.first.senderNumber, '8801711111111');
  });

  test('missing or null statement is an empty list', () async {
    expect(
      _ok(
        await _load(const Response(statusCode: 200, body: <String, dynamic>{})),
      ),
      isEmpty,
    );
    expect(
      _ok(
        await _load(const Response(statusCode: 200, body: {'statement': null})),
      ),
      isEmpty,
    );
  });

  test('a body that is not a map is a failure', () async {
    for (final body in <Object?>[null, 'oops', <Object?>[]]) {
      _fail(await _load(Response(statusCode: 200, body: body)));
    }
  });

  test('a statement that is not a list is a failure', () async {
    _fail(
      await _load(const Response(statusCode: 200, body: {'statement': 'nope'})),
    );
    _fail(
      await _load(
        const Response(
          statusCode: 200,
          body: {
            'statement': {'a': 1},
          },
        ),
      ),
    );
  });

  test('a row that is not a map is skipped', () async {
    final items = _ok(
      await _load(
        Response(
          statusCode: 200,
          body: {
            'statement': [_row('A'), 'junk', null, 3, _row('B')],
          },
        ),
      ),
    );
    expect(items.map((i) => i.txCode), ['A', 'B']);
  });

  test('a non-200 is a failure carrying status and server message', () async {
    final f = _fail(
      await _load(const Response(statusCode: 500, body: {'message': 'boom'})),
    );
    expect(f.statusCode, 500);
    expect(f.message, 'boom');
  });

  test('a transport failure (status 1, no body) is a failure', () async {
    expect(_fail(await _load(const Response(statusCode: 1))).statusCode, 1);
  });

  test('the injected allowlist gates rows without a wire flag', () async {
    final items = _ok(
      await _load(
        Response(
          statusCode: 200,
          body: {
            'statement': [
              _row('A', {'transactionType': 'LISTED'}),
              _row('B', {'transactionType': 'OTHER'}),
              _row('C', {'transactionType': 'OTHER', 'isDownloadable': true}),
              _row('', {'transactionType': 'LISTED'}),
            ],
          },
        ),
        isListed: (t) => t == 'LISTED',
      ),
    );
    expect(items.map((i) => i.isDownloadable), [true, false, true, false]);
  });

  test('never throws, even when the allowlist does', () async {
    final r = await _load(
      Response(
        statusCode: 200,
        body: {
          'statement': [_row('A')],
        },
      ),
      isListed: (_) => throw StateError('x'),
    );
    _fail(r);
  });
}
