class BankTransferModel {
  BankTransferModel({
    required this.bankCode,
    required this.bankName,
    required this.bankShortName,
    required this.logo,
    required this.accountType,
    required this.addMoneyVisibility,
    required this.transferMoneyVisibility,
    required this.addMoneyLinkRequired,
    required this.transferMoneyLinkRequired,
    required this.directConnect,
  });

  final String bankCode;
  final String bankName;
  final String bankShortName;
  final String logo;
  final String accountType;
  final bool addMoneyVisibility;
  final bool transferMoneyVisibility;
  final bool addMoneyLinkRequired;
  final bool transferMoneyLinkRequired;
  final bool directConnect;

  factory BankTransferModel.fromJson(Map<String, dynamic> json) {
    return BankTransferModel(
      bankCode: json["bankCode"] ?? "",
      bankName: json["bankName"] ?? "",
      bankShortName: json["bankShortName"] ?? "",
      logo: json["logo"] ?? "",
      accountType: json["accountType"] ?? "",
      addMoneyVisibility: json["addMoneyVisibility"] ?? false,
      transferMoneyVisibility: json["transferMoneyVisibility"] ?? false,
      addMoneyLinkRequired: json["addMoneyLinkRequired"] ?? false,
      transferMoneyLinkRequired: json["transferMoneyLinkRequired"] ?? false,
      directConnect: json["directConnect"] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        "bankCode": bankCode,
        "bankName": bankName,
        "bankShortName": bankShortName,
        "logo": logo,
        "accountType": accountType,
        "addMoneyVisibility": addMoneyVisibility,
        "transferMoneyVisibility": transferMoneyVisibility,
        "addMoneyLinkRequired": addMoneyLinkRequired,
        "transferMoneyLinkRequired": transferMoneyLinkRequired,
        "directConnect": directConnect,
      };
}
