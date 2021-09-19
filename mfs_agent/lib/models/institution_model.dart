class InstitutionModel {
  String id;
  String description;
  String iconSource;
  String code;
  InstitutionModel({this.id, this.description, this.iconSource, this.code});

  InstitutionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    description = json['description'];
    iconSource = json['iconSource'];
    code = json['code'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['description'] = this.description;
    data['iconSource'] = this.iconSource;
    data['code'] = this.code;
    return data;
  }
}
