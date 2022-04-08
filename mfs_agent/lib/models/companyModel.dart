import 'dart:math';

class CompanyModel {
  String id;
  String description;
  String iconSource;
  String code;
  int flow;
  CompanyModel(
      {this.id, this.description, this.iconSource, this.code, this.flow});

  /// Generate a random value for the flow
  int random(min, max) {
    return min + Random().nextInt(max - min);
  }

  CompanyModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    description = json['description'];
    iconSource = json['iconSource'];
    code = json['code'];
    flow = random(1, 3);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['description'] = this.description;
    data['iconSource'] = this.iconSource;
    data['code'] = this.code;
    data['flow'] = this.flow;
    return data;
  }
}
