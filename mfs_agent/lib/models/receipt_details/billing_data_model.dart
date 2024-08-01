import 'package:agentapp/models/receipt_details/bill_details_model.dart';

class BillingDataModel {
  final String title;
  final List<BillDetailsModel> billDetails;

  BillingDataModel({this.billDetails, this.title});

  // BillingDataModel.fromJson(Map<String, dynamic> json) {
  //   billDetails = json['billDetails'] == null
  //       ? []
  //       : List<BillDetailsModel>.from(
  //           json['billDetails'].map((BillDetailsModel x) => x.toJson())).toList();
  //   title = json['title'];
  // }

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
    if (this.billDetails != null) {
      data['billDetails'] = this.billDetails.map((v) => v.toJson()).toList();
    }
    data['title'] = this.title;
    return data;
  }
}
