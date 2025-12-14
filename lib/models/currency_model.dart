import 'package:json_annotation/json_annotation.dart';

part 'currency_model.g.dart';

@JsonSerializable()
class CurrencyModel {
  final String code;
  final String name;
  final String symbol;
  final String flag;

  CurrencyModel({
    required this.code,
    required this.name,
    required this.symbol,
    required this.flag,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) =>
      _$CurrencyModelFromJson(json);

  Map<String, dynamic> toJson() => _$CurrencyModelToJson(this);

  @override
  String toString() => '$code - $name';
}

@JsonSerializable()
class ExchangeRateResponse {
  final String base;
  final Map<String, double> rates;
  final int timestamp;

  ExchangeRateResponse({
    required this.base,
    required this.rates,
    required this.timestamp,
  });

  factory ExchangeRateResponse.fromJson(Map<String, dynamic> json) =>
      _$ExchangeRateResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ExchangeRateResponseToJson(this);
}

@JsonSerializable()
class ConversionHistory {
  final String id;
  final double amount;
  final String fromCurrency;
  final String toCurrency;
  final double result;
  final double rate;
  final DateTime timestamp;

  ConversionHistory({
    required this.id,
    required this.amount,
    required this.fromCurrency,
    required this.toCurrency,
    required this.result,
    required this.rate,
    required this.timestamp,
  });

  factory ConversionHistory.fromJson(Map<String, dynamic> json) =>
      _$ConversionHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$ConversionHistoryToJson(this);
}