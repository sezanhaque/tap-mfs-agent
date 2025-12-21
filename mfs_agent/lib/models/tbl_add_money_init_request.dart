import 'dart:convert';

class TBLAddMoneyInitRequest {
  final String accountName;
  final String accountNumber;
  final String pin;
  final String purpose;
  final String amount;
  final bool isSave;
  final String bankCode;

  TBLAddMoneyInitRequest({
    required this.accountName,
    required this.accountNumber,
    required this.pin,
    required this.purpose,
    required this.amount,
    required this.isSave,
    required this.bankCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'accountName': accountName,
      'accountNumber': accountNumber,
      'pin': base64.encode(utf8.encode(pin)),
      'purpose': purpose,
      'amount': amount,
      'isSave': isSave,
      'bankCode': bankCode,
    };
  }
}
