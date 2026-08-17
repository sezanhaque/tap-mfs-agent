import 'package:json_annotation/json_annotation.dart';

import '../../api/encrypted_query_payload.dart';

part 'dso_number_request_param.g.dart';

/// Typed GET query payload for `/GetAgentDistributorData`.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createFactory: false)
class DsoNumberRequestParam implements EncryptedQueryPayload {
  const DsoNumberRequestParam({required this.userNumber});

  @JsonKey(name: 'UserNumber')
  final String userNumber;

  @override
  Map<String, dynamic> toJson() => _$DsoNumberRequestParamToJson(this);
}
