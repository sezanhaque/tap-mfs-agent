class TokenItemModel {
  final String? id;
  final String? description;
  final String? code;
  final dynamic targetType;
  final bool? activeStatus;
  final String? iconSource;
  final dynamic labelView;
  final dynamic defaultNoOfMonth;
  final dynamic termsAndConditions;

  TokenItemModel({
    this.id,
    this.description,
    this.code,
    this.targetType,
    this.activeStatus,
    this.iconSource,
    this.labelView,
    this.defaultNoOfMonth,
    this.termsAndConditions,
  });

  factory TokenItemModel.fromMap(Map<String, dynamic> json) => TokenItemModel(
        id: json["id"],
        description: json["description"],
        code: json["code"],
        targetType: json["targetType"],
        activeStatus: json["activeStatus"],
        iconSource: json["iconSource"],
        labelView: json["labelView"],
        defaultNoOfMonth: json["defaultNoOfMonth"],
        termsAndConditions: json["termsAndConditions"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "description": description,
        "code": code,
        "targetType": targetType,
        "activeStatus": activeStatus,
        "iconSource": iconSource,
        "labelView": labelView,
        "defaultNoOfMonth": defaultNoOfMonth,
        "termsAndConditions": termsAndConditions,
      };

  TokenItemModel copyWith({
    String? id,
    String? description,
    String? code,
    dynamic targetType,
    bool? activeStatus,
    String? iconSource,
    dynamic labelView,
    dynamic defaultNoOfMonth,
    dynamic termsAndConditions,
  }) =>
      TokenItemModel(
        id: id ?? this.id,
        description: description ?? this.description,
        code: code ?? this.code,
        targetType: targetType ?? this.targetType,
        activeStatus: activeStatus ?? this.activeStatus,
        iconSource: iconSource ?? this.iconSource,
        labelView: labelView ?? this.labelView,
        defaultNoOfMonth: defaultNoOfMonth ?? this.defaultNoOfMonth,
        termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      );
}
