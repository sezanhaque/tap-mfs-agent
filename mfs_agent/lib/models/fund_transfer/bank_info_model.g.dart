// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_info_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BankInfoModel _$BankInfoModelFromJson(Map<String, dynamic> json) =>
    _BankInfoModel(
      bankCode: json['bankCode'] as String,
      bankName: json['bankName'] as String,
      bankShortName: json['bankShortName'] as String? ?? "",
      logo: json['logo'] as String? ?? "",
      accountType:
          $enumDecodeNullable(
            _$AccountTypeEnumMap,
            json['accountType'],
            unknownValue: AccountType.unknown,
          ) ??
          AccountType.unknown,
      addMoneyVisibility: json['addMoneyVisibility'] as bool? ?? false,
      transferMoneyVisibility:
          json['transferMoneyVisibility'] as bool? ?? false,
      addMoneyLinkRequired: json['addMoneyLinkRequired'] as bool? ?? false,
      transferMoneyLinkRequired:
          json['transferMoneyLinkRequired'] as bool? ?? false,
      directConnect: json['directConnect'] as bool? ?? false,
    );

Map<String, dynamic> _$BankInfoModelToJson(_BankInfoModel instance) =>
    <String, dynamic>{
      'bankCode': instance.bankCode,
      'bankName': instance.bankName,
      'bankShortName': instance.bankShortName,
      'logo': instance.logo,
      'accountType': _$AccountTypeEnumMap[instance.accountType]!,
      'addMoneyVisibility': instance.addMoneyVisibility,
      'transferMoneyVisibility': instance.transferMoneyVisibility,
      'addMoneyLinkRequired': instance.addMoneyLinkRequired,
      'transferMoneyLinkRequired': instance.transferMoneyLinkRequired,
      'directConnect': instance.directConnect,
    };

const _$AccountTypeEnumMap = {
  AccountType.BANK: 'Bank',
  AccountType.CARD: 'Card',
  AccountType.unknown: 'unknown',
};
