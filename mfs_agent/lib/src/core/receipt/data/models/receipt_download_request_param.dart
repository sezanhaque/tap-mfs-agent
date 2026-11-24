import 'package:json_annotation/json_annotation.dart';

import 'package:agentapp/data/api/encrypted_query_payload.dart';

part 'receipt_download_request_param.g.dart';

/// Typed GET query payload for `/receipt_download`.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createFactory: false)
class ReceiptDownloadRequestParam implements EncryptedQueryPayload {
  const ReceiptDownloadRequestParam({
    required this.transactionId,
    required this.transactionType,
  });

  final String transactionId;
  final String transactionType;

  @override
  Map<String, dynamic> toJson() => _$ReceiptDownloadRequestParamToJson(this);
}
