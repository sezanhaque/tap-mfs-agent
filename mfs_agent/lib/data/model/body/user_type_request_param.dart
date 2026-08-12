import 'package:json_annotation/json_annotation.dart';

import '../../api/encrypted_query_payload.dart';

part 'user_type_request_param.g.dart';

/// Typed GET query payload for `/user_type`.
///
/// [userNumber] carries the same value the plaintext query used to: the msisdn
/// with the `88` country prefix, built at the call site.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createFactory: false)
class UserTypeRequestParam implements EncryptedQueryPayload {
  const UserTypeRequestParam({required this.userNumber});

  final String userNumber;

  @override
  Map<String, dynamic> toJson() => _$UserTypeRequestParamToJson(this);
}
