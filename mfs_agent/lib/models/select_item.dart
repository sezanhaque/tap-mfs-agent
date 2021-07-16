class SelectItem {
  String key;
  String value;
  bool isSelected;

  SelectItem({this.key, this.value, this.isSelected});

  SelectItem.fromJson(Map<String, dynamic> json) {
    key = json['key'];
    value = json['value'];
    isSelected = json['isSelected'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['key'] = this.key;
    data['value'] = this.value;
    data['isSelected'] = this.isSelected;
    return data;
  }
}
