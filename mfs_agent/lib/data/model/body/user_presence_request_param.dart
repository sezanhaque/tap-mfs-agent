import 'package:json_annotation/json_annotation.dart';

import '../../api/encrypted_query_payload.dart';

part 'user_presence_request_param.g.dart';

/// Typed GET query payload for the `/user_presence` check.
///
/// Travels to the interceptor in `RequestOptions.extra` (Retrofit `@Extras()`),
/// not as `@Query`, so the live object is serialized + encrypted into a single
/// `?data=` param. Field names are the server contract.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createFactory: false)
class UserPresenceRequestParam implements EncryptedQueryPayload {
  const UserPresenceRequestParam({required this.userNumber});

  final String userNumber;

  @override
  Map<String, dynamic> toJson() => _$UserPresenceRequestParamToJson(this);
}
