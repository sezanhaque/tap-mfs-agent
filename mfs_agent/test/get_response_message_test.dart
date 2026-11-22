import 'package:agentapp/helper/app_utlis.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  final fallback = 'something_went_wrong'.tr;

  String msg(dynamic body) =>
      getResponseMessage(Response(statusCode: 200, body: body));

  test('reads message from decoded Map body', () {
    expect(
      msg({'status': 'failed', 'status_code': 101, 'message': 'User All ready Exist'}),
      'User All ready Exist',
    );
  });

  test('reads message from JSON string body', () {
    expect(msg('{"message":"User All ready Exist"}'), 'User All ready Exist');
  });

  test('falls back on non-JSON, non-string message, or null body', () {
    expect(msg('<html>502</html>'), fallback);
    expect(msg({'message': {'nested': 'x'}}), fallback);
    expect(msg({'message': ''}), fallback);
    expect(msg(null), fallback);
  });
}
