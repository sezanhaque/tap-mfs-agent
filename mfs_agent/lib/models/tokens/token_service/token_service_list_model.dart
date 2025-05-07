import 'package:agentapp/models/tokens/token_service/token_item_model.dart';

class TokenServiceListModel {
  final int? categoryId;
  final String? categoryTitle;
  final String? categoryIconSource;
  final bool? activeStatus;
  final int? sequenceNumber;
  final List<TokenItemModel>? itemList;

  TokenServiceListModel({
    this.categoryId,
    this.categoryTitle,
    this.categoryIconSource,
    this.activeStatus,
    this.sequenceNumber,
    this.itemList,
  });

  factory TokenServiceListModel.fromMap(Map<String, dynamic> json) =>
      TokenServiceListModel(
        categoryId: json["categoryId"],
        categoryTitle: json["categoryTitle"],
        categoryIconSource: json["categoryIconSource"],
        activeStatus: json["activeStatus"],
        sequenceNumber: json["sequenceNumber"],
        itemList: json["itemList"] == null
            ? []
            : List<TokenItemModel>.from(
                json["itemList"]!.map((x) => TokenItemModel.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
        "categoryId": categoryId,
        "categoryTitle": categoryTitle,
        "categoryIconSource": categoryIconSource,
        "activeStatus": activeStatus,
        "sequenceNumber": sequenceNumber,
        "itemList": itemList == null
            ? []
            : List<dynamic>.from(itemList!.map((x) => x.toMap())),
      };

  TokenServiceListModel copyWith({
    int? categoryId,
    String? categoryTitle,
    String? categoryIconSource,
    bool? activeStatus,
    int? sequenceNumber,
    List<TokenItemModel>? itemList,
  }) =>
      TokenServiceListModel(
        categoryId: categoryId ?? this.categoryId,
        categoryTitle: categoryTitle ?? this.categoryTitle,
        categoryIconSource: categoryIconSource ?? this.categoryIconSource,
        activeStatus: activeStatus ?? this.activeStatus,
        sequenceNumber: sequenceNumber ?? this.sequenceNumber,
        itemList: itemList ?? this.itemList,
      );
}
