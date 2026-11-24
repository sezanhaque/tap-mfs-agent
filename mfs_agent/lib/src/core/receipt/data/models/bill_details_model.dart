class BillDetailsModel {
  final String? label;
  final String? value;

  BillDetailsModel({required this.label, required this.value});

  factory BillDetailsModel.fromJson(Map<String, dynamic> json) {
    return BillDetailsModel(label: json['label'], value: json['value']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['label'] = label;
    data['value'] = value;
    return data;
  }
}
