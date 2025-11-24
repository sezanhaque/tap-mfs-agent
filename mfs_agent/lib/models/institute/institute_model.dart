class InstituteModel {
  final int? id;
  final String? code;
  final String? name;
  final String? logo;
  final int? flow;

  InstituteModel({
    required this.id,
    required this.code,
    required this.name,
    required this.logo,
    required this.flow,
  });

  factory InstituteModel.fromJson(Map<String, dynamic> json) {
    return InstituteModel(
      id: json['id'],
      code: json['code'] as String?,
      name: json['name'] ?? "",
      logo: json['logo'] ?? "",
      flow: json['flow'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    data['id'] = id;
    data['code'] = code;
    data['name'] = name;
    data['logo'] = logo;
    data['flow'] = flow;

    return data;
  }
}
