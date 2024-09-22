
/// Model to use dynamic response from api where
/// there will be key, value, label pair.
class Payload {
  Payload({
    this.label,
    this.value,
    this.key,
  });

  final String label;
  final String value;
  final String key;

  factory Payload.fromJson(Map<String, dynamic> json) {
    return Payload(
      label: json["label"] ?? "",
      value: json["value"] ?? "",
      key: json["key"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "label": label,
        "value": value,
        "key": key,
      };
}
