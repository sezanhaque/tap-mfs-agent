import 'dart:convert';

class TBLAddMoneyInitRequest {
  final String accountName;
  final String accountNumber;
  final String purpose;
  final String amount;
  final bool isSave;
  final String bankCode;

  TBLAddMoneyInitRequest({
    required this.accountName,
    required this.accountNumber,
    required this.purpose,
    required this.amount,
    required this.isSave,
    required this.bankCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'accountName': accountName,
      'accountNumber': accountNumber,
      'purpose': purpose,
      'amount': amount,
      'isSave': isSave,
      'bankCode': bankCode,
    };
  }
}
