class LivenessResponseBody {
  final List<String>? detectedActions;
  final List<String>? matchedSequence;
  final double? matchRatio;
  final int? matchValue;
  final bool? livenessCheck;
  final String? image; // Base64 encoded captured image

  LivenessResponseBody({
    this.detectedActions,
    this.matchedSequence,
    this.matchRatio,
    this.matchValue,
    this.livenessCheck,
    this.image,
  });

  factory LivenessResponseBody.fromMap(Map<String, dynamic> map) {
    return LivenessResponseBody(
      detectedActions: map["detectedActions"] != null
          ? List<String>.from(map["detectedActions"])
          : null,
      matchedSequence: map["matchedSequence"] != null
          ? List<String>.from(map["matchedSequence"])
          : null,
      matchRatio: map["matchRatio"] != null
          ? (map["matchRatio"] as num).toDouble()
          : null,
      matchValue: map["matchValue"] != null
          ? (map["matchValue"] as num).toInt()
          : null,
      livenessCheck: map["livenessCheck"],
      image: map["image"],
    );
  }
}
