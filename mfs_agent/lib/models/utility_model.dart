import 'package:agentapp/models/company_model.dart';

class UtilityModel {
  int? categoryId;
  String? categoryTitle;
  String? categoryIconSource;
  List<CompanyModel>? itemList;
  UtilityModel({
    this.categoryId,
    this.categoryTitle,
    this.categoryIconSource,
    this.itemList,
  });

  UtilityModel.fromJson(Map<String, dynamic> json) {
    categoryId = json['categoryId'];
    categoryTitle = json['categoryTitle'];
    categoryIconSource = json['categoryIconSource'];
    itemList = json['itemList'] == null
        ? []
        : List<CompanyModel>.from(
            json['itemList'].map((item) => CompanyModel.fromJson(item)),
          );
  }
}
