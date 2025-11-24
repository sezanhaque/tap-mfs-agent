class InsuranceModel {
  final int? id;
  final String? code;
  final String? name;
  final String? logo;
  final int? flow;

  InsuranceModel({
    required this.id,
    required this.code,
    required this.name,
    required this.logo,
    required this.flow,
  });

  factory InsuranceModel.fromJson(Map<String, dynamic> json) {
    return InsuranceModel(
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
