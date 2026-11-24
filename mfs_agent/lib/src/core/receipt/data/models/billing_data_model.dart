import 'package:agentapp/src/core/receipt/data/models/bill_details_model.dart';

class BillingDataModel {
  final String? title;
  final List<BillDetailsModel>? billDetails;

  BillingDataModel({required this.billDetails, required this.title});

  factory BillingDataModel.fromJson(Map<String, dynamic> json) {
    final list = (json['billDetails'] as List?) ?? const [];

    List<BillDetailsModel> billDetailList = list
        .map((i) => BillDetailsModel.fromJson(i))
        .toList();

    return BillingDataModel(title: json['title'], billDetails: billDetailList);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['billDetails'] = billDetails?.map((v) => v.toJson()).toList();
    data['title'] = title;
    return data;
  }
}
