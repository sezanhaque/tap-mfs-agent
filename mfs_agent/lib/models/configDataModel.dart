class ConfigDataModel {
  ConfigDataModel({
    required this.featuresConfigList,
  });

  final List<FeaturesConfigList> featuresConfigList;

  factory ConfigDataModel.fromJson(Map<String, dynamic> json) {
    return ConfigDataModel(
      featuresConfigList: json["featuresConfigList"] == null
          ? []
          : List<FeaturesConfigList>.from(json["featuresConfigList"]!
              .map((x) => FeaturesConfigList.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "featuresConfigList":
            featuresConfigList.map((x) => x.toJson()).toList(),
      };
}

class FeaturesConfigList {
  FeaturesConfigList({
    required this.featureName,
    required this.code,
    required this.minAmount,
    required this.maxAmount,
  });

  final String? featureName;
  final String? code;
  final int? minAmount;
  final int? maxAmount;

  factory FeaturesConfigList.fromJson(Map<String, dynamic> json) {
    return FeaturesConfigList(
      featureName: json["featureName"],
      code: json["code"],
      minAmount: json["minAmount"],
      maxAmount: json["maxAmount"],
    );
  }

  Map<String, dynamic> toJson() => {
        "featureName": featureName,
        "code": code,
        "minAmount": minAmount,
        "maxAmount": maxAmount,
      };
}
