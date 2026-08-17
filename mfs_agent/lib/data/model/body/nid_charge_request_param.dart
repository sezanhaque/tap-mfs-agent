import 'package:json_annotation/json_annotation.dart';

import '../../api/encrypted_query_payload.dart';

part 'nid_charge_request_param.g.dart';

/// Typed GET query payload for `/nid_fee_amount`.
///
/// The keys match the plaintext query this replaced byte-for-byte (`nidNo`,
/// `correctionType`, `serviceType`) — the middleware decrypts `data` and reads it
/// as that same param map. [correctionType] and [serviceType] stay `int` on
/// purpose: travelling in `@Extras()` means they reach the server as JSON numbers
/// instead of the stringified params a plaintext query would have produced.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createFactory: false)
class NidChargeRequestParam implements EncryptedQueryPayload {
  const NidChargeRequestParam({
    required this.nidNo,
    required this.correctionType,
    required this.serviceType,
  });

  final String nidNo;
  final int correctionType;
  final int serviceType;

  @override
  Map<String, dynamic> toJson() => _$NidChargeRequestParamToJson(this);
}
