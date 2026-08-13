// `@JsonKey` on a Freezed constructor parameter is forwarded to the generated
// field, which the analyzer cannot see. This is the workaround Freezed
// documents for that false positive.
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'bank_info_model.freezed.dart';
part 'bank_info_model.g.dart';

@freezed
sealed class BankInfoModel with _$BankInfoModel {
  const factory BankInfoModel({
    required String bankCode,
    required String bankName,
    @Default("") String bankShortName,
    @Default("") String logo,
    // A bank type the app does not know about must not take down the whole
    // list, so unrecognised values decode to [AccountType.unknown].
    @JsonKey(unknownEnumValue: AccountType.unknown)
    @Default(AccountType.unknown)
    AccountType accountType,
    @Default(false) bool addMoneyVisibility,
    @Default(false) bool transferMoneyVisibility,
    @Default(false) bool addMoneyLinkRequired,
    @Default(false) bool transferMoneyLinkRequired,
    @Default(false) bool directConnect,
  }) = _BankInfoModel;

  factory BankInfoModel.fromJson(Map<String, dynamic> json) =>
      _$BankInfoModelFromJson(json);
}

enum AccountType {
  @JsonValue("Bank")
  BANK,
  @JsonValue("Card")
  CARD,
  unknown,
}
