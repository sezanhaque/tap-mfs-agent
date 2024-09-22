class NidServiceModel {
  int? id;
  String? description;
  String? amount;

  NidServiceModel({this.id, this.description, this.amount});
  NidServiceModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    amount = json['amount'];
    description = json['description'];
  }
}
