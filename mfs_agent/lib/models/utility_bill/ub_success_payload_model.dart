class UbSuccessPayload {
  UbSuccessPayload(
      {required this.trxRefNo,
      required this.charge,
      required this.message,
      required this.txDatetime});

  final String trxRefNo;
  final double charge;
  final String message;
  final String txDatetime;

  Map<String, dynamic> toJson() {
    return {
      "trxRefNo": trxRefNo,
      "charge": charge,
      "message": message,
      "txDatetime": txDatetime
    };
  }

  factory UbSuccessPayload.fromJson(Map<String, dynamic> json) {
    return UbSuccessPayload(
        trxRefNo: json["trxRefNo"],
        charge: json["charge"],
        message: json["message"],
        txDatetime: json["txDatetime"]);
  }

  @override
  String toString() {
    return 'UtilityBillSuccessPayload{trxRefNo: $trxRefNo, charge: $charge, message: $message}';
  }
}
