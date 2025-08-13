class ArmyRecrtCircularListDataModel {
  final String? circularName;
  final String? circularDetails;
  final int? circularId;
  final String? circularDocUrl;
  final String? circularDocName;
  final String? logo;
  final bool? isActive;

  ArmyRecrtCircularListDataModel({
    this.circularName,
    this.circularDetails,
    this.circularId,
    this.circularDocUrl,
    this.circularDocName,
    this.logo,
    this.isActive,
  });

  factory ArmyRecrtCircularListDataModel.fromJson(Map<String, dynamic> json) =>
      ArmyRecrtCircularListDataModel(
        circularName: json["circularName"],
        circularDetails: json["circularDetails"],
        circularId: json["circularId"],
        circularDocUrl: json["circularDocUrl"],
        circularDocName: json["circularDocName"],
        logo: json["logo"],
        isActive: json["isActive"],
      );

  Map<String, dynamic> toJson() => {
        "circularName": circularName,
        "circularDetails": circularDetails,
        "circularId": circularId,
        "circularDocUrl": circularDocUrl,
        "circularDocName": circularDocName,
        "logo": logo,
        "isActive": isActive,
      };
}
