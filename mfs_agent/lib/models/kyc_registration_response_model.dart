class KycRegistrationResponseModel {
  KycRegistrationResponseModel({
    required this.code,
    required this.message,
    required this.status,
    required this.statusCode,
  });

  final String? code;
  final String? message;
  final String? status;
  final int? statusCode;

  factory KycRegistrationResponseModel.fromJson(Map<String, dynamic> json) {
    return KycRegistrationResponseModel(
      code: json["code"],
      message: json["message"],
      status: json["status"],
      statusCode: json["status_code"],
    );
  }

  Map<String, dynamic> toJson() => {
        "code": code,
        "message": message,
        "status": status,
        "status_code": statusCode,
      };
}
