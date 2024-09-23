class KycRegistrationResponseModel {
  final String status;
  final int statusCode;
  final String message;

  KycRegistrationResponseModel({
    required this.status,
    required this.statusCode,
    required this.message,
  });

  factory KycRegistrationResponseModel.fromJson(Map<String, dynamic> json) {
    return KycRegistrationResponseModel(
      status: json["status"],
      statusCode: json["status_code"],
      message: json["message"],
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "status_code": statusCode,
        "message": message,
      };
}
