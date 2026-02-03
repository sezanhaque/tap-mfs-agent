import 'liveness_response.dart';

class LivenessModel {
  final bool match;
  final bool livenessOk;
  final String? responseId;
  // final String? rawResponse;
  final LivenessResponse? rawResponse;
  final String? error;

  LivenessModel({
    required this.match,
    required this.livenessOk,
    this.responseId,
    this.rawResponse,
    this.error,
  });

  factory LivenessModel.fromMap(Map<String, dynamic> map) {
    return LivenessModel(
      match: map["match"] ?? false,
      livenessOk: map["livenessOk"] ?? false,
      responseId: map["responseId"],
      // rawResponse: map["rawResponse"],

      rawResponse: map["rawResponse"] != null
          ? LivenessResponse.fromMap(map["rawResponse"])
          : null,
      error: map["error"],
    );
  }

  LivenessModel copyWith({
    bool? match,
    bool? livenessOk,
    String? responseId,
    LivenessResponse? rawResponse,
    String? error,
  }) {
    return LivenessModel(
      match: match ?? this.match,
      livenessOk: livenessOk ?? this.livenessOk,
      responseId: responseId ?? this.responseId,
      rawResponse: rawResponse ?? this.rawResponse,
      error: error ?? this.error,
    );
  }
}
