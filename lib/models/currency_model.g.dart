// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currency_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CurrencyModel _$CurrencyModelFromJson(Map<String, dynamic> json) =>
    CurrencyModel(
      code: json['code'] as String,
      name: json['name'] as String,
      symbol: json['symbol'] as String,
      flag: json['flag'] as String,
    );

Map<String, dynamic> _$CurrencyModelToJson(CurrencyModel instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
      'symbol': instance.symbol,
      'flag': instance.flag,
    };

ExchangeRateResponse _$ExchangeRateResponseFromJson(
        Map<String, dynamic> json) =>
    ExchangeRateResponse(
      base: json['base'] as String,
      rates: (json['rates'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      timestamp: (json['timestamp'] as num).toInt(),
    );

Map<String, dynamic> _$ExchangeRateResponseToJson(
        ExchangeRateResponse instance) =>
    <String, dynamic>{
      'base': instance.base,
      'rates': instance.rates,
      'timestamp': instance.timestamp,
    };

ConversionHistory _$ConversionHistoryFromJson(Map<String, dynamic> json) =>
    ConversionHistory(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      fromCurrency: json['fromCurrency'] as String,
      toCurrency: json['toCurrency'] as String,
      result: (json['result'] as num).toDouble(),
      rate: (json['rate'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$ConversionHistoryToJson(ConversionHistory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'amount': instance.amount,
      'fromCurrency': instance.fromCurrency,
      'toCurrency': instance.toCurrency,
      'result': instance.result,
      'rate': instance.rate,
      'timestamp': instance.timestamp.toIso8601String(),
    };
