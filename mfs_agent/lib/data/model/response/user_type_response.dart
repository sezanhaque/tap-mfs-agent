import 'package:json_annotation/json_annotation.dart';

part 'user_type_response.g.dart';

/// `/user_type` response — recipient classification (User / Merchant) plus the
/// display name used on the transaction screens.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
@JsonSerializable(createToJson: false)
class UserTypeResponse {
  const UserTypeResponse({this.userType, this.userName, this.message});

  factory UserTypeResponse.fromJson(Map<String, dynamic> json) =>
      _$UserTypeResponseFromJson(json);

  final String? userType;
  final String? userName;
  final String? message;
}
