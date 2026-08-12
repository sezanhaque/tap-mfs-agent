import 'package:json_annotation/json_annotation.dart';

import '../../api/encrypted_query_payload.dart';

part 'user_registration_status_request_param.g.dart';

/// Typed GET query payload for `/GetUserRegistrationStatus` (customer
/// registration status lookup during agent-assisted onboarding).
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createFactory: false)
class UserRegistrationStatusRequestParam implements EncryptedQueryPayload {
  const UserRegistrationStatusRequestParam({required this.userNumber});

  final String userNumber;

  @override
  Map<String, dynamic> toJson() =>
      _$UserRegistrationStatusRequestParamToJson(this);
}
