import 'package:freezed_annotation/freezed_annotation.dart';

part 'bank_info_model.freezed.dart';
part 'bank_info_model.g.dart';

@freezed
sealed class BankInfoModel with _$BankInfoModel {
  const factory BankInfoModel({
    @JsonKey(name: "bankCode")
    required String bankCode,
    @JsonKey(name: "bankName")
    required String bankName,
    @JsonKey(name: "bankShortName")
    required String bankShortName,
    @JsonKey(name: "logo")
    required String logo,
    @JsonKey(name: "accountType")
    required AccountType accountType,
    @JsonKey(name: "addMoneyVisibility")
    required bool addMoneyVisibility,
    @JsonKey(name: "transferMoneyVisibility")
    required bool transferMoneyVisibility,
    @JsonKey(name: "addMoneyLinkRequired")
    required bool addMoneyLinkRequired,
    @JsonKey(name: "transferMoneyLinkRequired")
    required bool transferMoneyLinkRequired,
    @JsonKey(name: "directConnect")
    required bool directConnect,
  }) = _BankInfoModel;

  factory BankInfoModel.fromJson(Map<String, dynamic> json) => _$BankInfoModelFromJson(json);
}

enum AccountType {
  @JsonValue("Bank")
  BANK,
  @JsonValue("Card")
  CARD
}
