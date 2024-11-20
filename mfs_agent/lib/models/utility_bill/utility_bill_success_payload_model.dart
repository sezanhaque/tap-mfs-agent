class UtilityBillSuccessPayload {
  UtilityBillSuccessPayload(
      {required this.trxRefNo, required this.charge, required this.message});

  final String trxRefNo;
  final double charge;
  final String message;

  Map<String, dynamic> toJson() {
    return {
      "trxRefNo": trxRefNo,
      "charge": charge,
      "message": message,
    };
  }

  factory UtilityBillSuccessPayload.fromJson(Map<String, dynamic> json) {
    return UtilityBillSuccessPayload(
        trxRefNo: json["trxRefNo"],
        charge: json["charge"],
        message: json["message"]);
  }

  @override
  String toString() {
    return 'UtilityBillSuccessPayload{trxRefNo: $trxRefNo, charge: $charge, message: $message}';
  }
}
