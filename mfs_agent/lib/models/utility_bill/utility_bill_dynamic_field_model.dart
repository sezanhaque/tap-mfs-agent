class UtilityBillDynamicFieldModel {
  UtilityBillDynamicFieldModel({
    required this.sequence,
    required this.name,
    required this.label,
    required this.type,
    required this.required,
    required this.dataType,
    required this.hint,
    required this.maxLen,
    required this.regex,
    required this.options,
  });

  final String sequence;
  final String name;
  final String label;
  final String type;
  final bool required;
  final String dataType;
  final String hint;
  final String maxLen;
  final String regex;
  final List<FieldOption> options;

  factory UtilityBillDynamicFieldModel.fromJson(Map<String, dynamic> json) {
    return UtilityBillDynamicFieldModel(
      sequence: json["sequence"] ?? "",
      name: json["name"] ?? "",
      label: json["label"] ?? "",
      type: json["type"] ?? "",
      required: json["required"] ?? false,
      dataType: json["dataType"] ?? "",
      hint: json["hint"] ?? "",
      maxLen: json["maxLen"] ?? "",
      regex: json["regex"] ?? "",
      options: json["options"] == null
          ? []
          : List<FieldOption>.from(json["options"]!.map((x) => FieldOption.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "sequence": sequence,
        "name": name,
        "label": label,
        "type": type,
        "required": required,
        "dataType": dataType,
        "hint": hint,
        "maxLen": maxLen,
        "regex": regex,
        "options": options.map((x) => x.toJson()).toList(),
      };
}

class FieldOption {
  FieldOption({
    required this.name,
    required this.value,
  });

  final String name;
  final String value;

  factory FieldOption.fromJson(Map<String, dynamic> json) {
    return FieldOption(
      name: json["name"] ?? "",
      value: json["value"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "name": name,
        "value": value,
      };
}
