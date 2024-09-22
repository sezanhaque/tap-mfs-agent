class ConfigDataModel {
  String? featureName;
  String? code;
  int? minAmount;
  int? maxAmount;
  ConfigDataModel(
      {this.featureName, this.code, this.minAmount, this.maxAmount});

  ConfigDataModel.fromJson(Map<String, dynamic> json) {
    featureName = json['featureName'];
    code = json['code'];
    minAmount = json['minAmount'];
    maxAmount = json['maxAmount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['featureName'] = this.featureName;
    data['code'] = this.code;
    data['minAmount'] = this.minAmount;
    data['maxAmount'] = this.maxAmount;
    return data;
  }
}
