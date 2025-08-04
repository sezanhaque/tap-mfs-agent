class ArmyRecrtFeesPayloadModel {
  final String id;
  final String name;
  final double fee;

  ArmyRecrtFeesPayloadModel({
    required this.id,
    required this.name,
    required this.fee,
  });

  factory ArmyRecrtFeesPayloadModel.fromJson(Map<String, dynamic> json) {
    return ArmyRecrtFeesPayloadModel(
      id: json['id'] as String,
      name: json['name'] as String,
      fee: (json['fee'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'fee': fee,
    };
  }
}
