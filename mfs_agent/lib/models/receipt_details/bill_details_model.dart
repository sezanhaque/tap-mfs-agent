class BillDetailsModel {
  final String label;
  final String value;

  BillDetailsModel({this.label, this.value});

  // BillDetailsModel.fromJson(Map<String, dynamic> json) {
  //   label = json['label'];
  //   value = json['value'];
  // }
  
  factory BillDetailsModel.fromJson(Map<String, dynamic> json) {
    return BillDetailsModel(
      label: json['label'],
      value: json['value'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['label'] = this.label;
    data['value'] = this.value;
    return data;
  }
}
