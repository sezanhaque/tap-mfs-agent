import 'dart:math';

import 'package:agentapp/util/app_constants.dart';

class CompanyModel {
  String? id;
  String? description;
  String? iconSource;
  String? code;
  int? flow;
  CompanyModel(
      {this.id, this.description, this.iconSource, this.code, this.flow});

  /// Generate a random value for the flow
  int? random(min, max) {
    return min + Random().nextInt(max - min);
  }

  CompanyModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    description = json['description'];
    // iconSource = json['iconSource'];
    iconSource = json['iconSource'].toString().contains("https://")
        ? json['iconSource']
        : AppConstants.FEES_BILLER_ICON_SOURCE + json['iconSource'];
    code = json['code'];
    flow = json['flow'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['description'] = this.description;
    // data['iconSource'] = this.iconSource;
    data['iconSource'] = this.iconSource!.contains("https://")
        ? this.iconSource
        : AppConstants.FEES_BILLER_ICON_SOURCE + this.iconSource!;
    data['code'] = this.code;
    data['flow'] = this.flow;
    return data;
  }
}
