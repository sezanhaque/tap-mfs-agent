class InstituteModel {
  final int? id;
  final String? code;
  final String? name;
  final String? logo;
  final int? flow;

  InstituteModel({required this.id, required this.code, required this.name, required this.logo, required this.flow});

  factory InstituteModel.fromJson(Map<String, dynamic> json) {
    return InstituteModel(
      id: json['id'] ?? null,
      code: json['code'] as String?,
      name: json['name'] ?? "",
      logo: json['logo'] ?? "",
      flow: json['flow'] ?? null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();

    data['id'] = this.id;
    data['code'] = this.code;
    data['name'] = this.name;
    data['logo'] = this.logo;
    data['flow'] = this.flow;

    return data;
  }
}
