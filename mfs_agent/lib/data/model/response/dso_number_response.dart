import 'package:json_annotation/json_annotation.dart';

part 'dso_number_response.g.dart';

/// `/GetAgentDistributorData` response — the DSR / distributor numbers a B2B
/// refund can be sent to. Either may be absent or empty; the amount-input screen
/// treats "both missing" as an error.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createToJson: false)
class DsoNumberResponse {
  const DsoNumberResponse({
    this.dsrNumber,
    this.distributorNumber,
    this.message,
  });

  factory DsoNumberResponse.fromJson(Map<String, dynamic> json) =>
      _$DsoNumberResponseFromJson(json);

  final String? dsrNumber;
  final String? distributorNumber;
  final String? message;
}
