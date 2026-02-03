import 'liveness_response_body.dart';

class LivenessResponse {
  final String? serviceType;
  final String? status;
  final String? message;
  final String? requestId;
  final LivenessResponseBody? body;

  LivenessResponse({
    this.serviceType,
    this.status,
    this.message,
    this.requestId,
    this.body,
  });

  factory LivenessResponse.fromMap(Map<String, dynamic> map) {
    return LivenessResponse(
      serviceType: map["serviceType"],
      status: map["status"],
      message: map["message"],
      requestId: map["requestId"],
      body: map["body"] != null
          ? LivenessResponseBody.fromMap(Map<String, dynamic>.from(map["body"]))
          : null,
    );
  }
}
