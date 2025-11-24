class MobileOperator {
  String? key;
  String? imagePath;
  bool? isSelected;
  String? name;

  MobileOperator({this.key, this.imagePath, this.isSelected, this.name});

  MobileOperator.fromJson(Map<String, dynamic> json) {
    key = json['key'];
    imagePath = json['value'];
    isSelected = json['isSelected'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['key'] = key;
    data['value'] = imagePath;
    data['isSelected'] = isSelected;
    data['name'] = name;
    return data;
  }
}
