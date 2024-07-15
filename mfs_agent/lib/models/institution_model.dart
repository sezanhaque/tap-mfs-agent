import 'package:agentapp/models/companyModel.dart';

class InstitutionModel extends CompanyModel {
  InstitutionModel();

  InstitutionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'].toString() ?? "";
    code = json['code'] ?? "";
    description = json['name'] ?? "";
    iconSource = json['logo'];
    flow = json['flow'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();

    data['id'] = this.id;
    data['code'] = this.code;
    data['name'] = this.description;
    data['logo'] = this.iconSource;
    data['flow'] = this.flow;

    return data;
  }
}
