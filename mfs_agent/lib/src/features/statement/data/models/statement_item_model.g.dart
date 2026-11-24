// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statement_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StatementItemModel _$StatementItemModelFromJson(Map<String, dynamic> json) =>
    _StatementItemModel(
      transactionType: _text(json['transactionType']),
      amount: _amount(json['amount']),
      transactionDate: _text(json['transactionDate']),
      txCode: _text(json['txCode']),
      senderNumber: _text(json['senderNumber']),
      receiverNumber: _text(json['receiverNumber']),
      senderName: _text(json['senderName']),
      receiverName: _text(json['receiverName']),
      actionType: _text(json['actionType']),
      isDownloadable: _flag(json['isDownloadable']),
    );

Map<String, dynamic> _$StatementItemModelToJson(_StatementItemModel instance) =>
    <String, dynamic>{
      'transactionType': instance.transactionType,
      'amount': instance.amount,
      'transactionDate': instance.transactionDate,
      'txCode': instance.txCode,
      'senderNumber': instance.senderNumber,
      'receiverNumber': instance.receiverNumber,
      'senderName': instance.senderName,
      'receiverName': instance.receiverName,
      'actionType': instance.actionType,
      'isDownloadable': instance.isDownloadable,
    };
