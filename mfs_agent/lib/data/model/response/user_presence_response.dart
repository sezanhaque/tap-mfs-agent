import 'package:json_annotation/json_annotation.dart';

part 'user_presence_response.g.dart';

/// `/user_presence` response — agent presence + verification state used by the
/// sign-in gate.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createToJson: false)
class UserPresenceResponse {
  const UserPresenceResponse({
    this.userStatus,
    this.verificationStatus,
    this.message,
  });

  factory UserPresenceResponse.fromJson(Map<String, dynamic> json) =>
      _$UserPresenceResponseFromJson(json);

  final String? userStatus;
  final String? verificationStatus;
  final String? message;
}
