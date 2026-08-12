import 'package:json_annotation/json_annotation.dart';

part 'user_registration_status_response.g.dart';

/// `/GetUserRegistrationStatus` response. The server uses PascalCase keys here,
/// hence the explicit [JsonKey] names.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createToJson: false)
class UserRegistrationStatusResponse {
  const UserRegistrationStatusResponse({
    this.registrationStatus,
    this.userType,
    this.message,
  });

  factory UserRegistrationStatusResponse.fromJson(Map<String, dynamic> json) =>
      _$UserRegistrationStatusResponseFromJson(json);

  @JsonKey(name: 'RegistrationStatus')
  final String? registrationStatus;

  @JsonKey(name: 'UserType')
  final String? userType;

  final String? message;
}
