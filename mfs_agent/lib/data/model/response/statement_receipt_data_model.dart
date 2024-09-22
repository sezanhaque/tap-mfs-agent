class StatementReceiptDataModel {
  var response;
  var billingInformation;
  var paymentInformation;
  String? logo;

  StatementReceiptDataModel(
      {this.response,
      this.billingInformation,
      this.paymentInformation,
      this.logo});

  StatementReceiptDataModel.fromJson(Map<String, dynamic> json) {
    response = json['response'];
    billingInformation = json['billingInformation'];
    paymentInformation = json['paymentInformation'];
    logo = json['logo'];
  }
}
