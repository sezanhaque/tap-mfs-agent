import 'package:agentapp/models/receipt_details/bill_details_model.dart';

class BillingDataModel {
  final String? title;
  final List<BillDetailsModel>? billDetails;

  BillingDataModel({required this.billDetails, required this.title});

  factory BillingDataModel.fromJson(Map<String, dynamic> json) {
    var list = json['billDetails'] as List;

    List<BillDetailsModel> billDetailList =
        list.map((i) => BillDetailsModel.fromJson(i)).toList();

    return BillingDataModel(
      title: json['title'],
      billDetails: billDetailList,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['billDetails'] = this.billDetails?.map((v) => v.toJson()).toList();
      data['title'] = this.title;
    return data;
  }
}
