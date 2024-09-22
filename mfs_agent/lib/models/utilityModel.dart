import 'package:agentapp/models/companyModel.dart';

class UtilityModel {
  int? categoryId;
  String? categoryTitle;
  String? categoryIconSource;
  List<CompanyModel>? itemList;
  UtilityModel(
      {this.categoryId,
      this.categoryTitle,
      this.categoryIconSource,
      this.itemList});

  UtilityModel.fromJson(Map<String, dynamic> json) {
    categoryId = json['categoryId'];
    categoryTitle = json['categoryTitle'];
    categoryIconSource = json['categoryIconSource'];
    itemList = json['itemList'] == null
        ? []
        : List<CompanyModel>.from(
            json['itemList'].map((item) => new CompanyModel.fromJson(item)));
  }
}
