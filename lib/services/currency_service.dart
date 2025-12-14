import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/currency_model.dart';
import 'storage_service.dart';

class CurrencyService {
  static const String baseUrl = 'https://api.exchangerate-api.com/v4/latest';

  Future<ExchangeRateResponse> getExchangeRates(String baseCurrency) async {
    // Check cache first
    final cached = StorageService.getCachedExchangeRates(baseCurrency);
    if (cached != null) {
      return ExchangeRateResponse(
        base: baseCurrency,
        rates: cached,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$baseCurrency'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = Map<String, double>.from(
          data['rates'].map((key, value) => MapEntry(key, value.toDouble())),
        );

        // Cache the rates
        await StorageService.cacheExchangeRates(baseCurrency, rates);

        return ExchangeRateResponse(
          base: data['base'],
          rates: rates,
          timestamp: data['time_last_updated'] ?? DateTime.now().millisecondsSinceEpoch,
        );
      } else {
        throw Exception('Gagal memuat data kurs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<double> convertCurrency({
    required String from,
    required String to,
    required double amount,
  }) async {
    try {
      final data = await getExchangeRates(from);
      
      if (data.rates.containsKey(to)) {
        final rate = data.rates[to]!;
        return amount * rate;
      } else {
        throw Exception('Mata uang tidak ditemukan');
      }
    } catch (e) {
      throw Exception('Error konversi: $e');
    }
  }

  List<CurrencyModel> getAllCurrencies() {
    return [
      CurrencyModel(code: 'USD', name: 'US Dollar', symbol: '\$', flag: '🇺🇸'),
      CurrencyModel(code: 'IDR', name: 'Indonesian Rupiah', symbol: 'Rp', flag: '🇮🇩'),
      CurrencyModel(code: 'EUR', name: 'Euro', symbol: '€', flag: '🇪🇺'),
      CurrencyModel(code: 'GBP', name: 'British Pound', symbol: '£', flag: '🇬🇧'),
      CurrencyModel(code: 'JPY', name: 'Japanese Yen', symbol: '¥', flag: '🇯🇵'),
      CurrencyModel(code: 'AUD', name: 'Australian Dollar', symbol: 'A\$', flag: '🇦🇺'),
      CurrencyModel(code: 'CAD', name: 'Canadian Dollar', symbol: 'C\$', flag: '🇨🇦'),
      CurrencyModel(code: 'CHF', name: 'Swiss Franc', symbol: 'Fr', flag: '🇨🇭'),
      CurrencyModel(code: 'CNY', name: 'Chinese Yuan', symbol: '¥', flag: '🇨🇳'),
      CurrencyModel(code: 'SGD', name: 'Singapore Dollar', symbol: 'S\$', flag: '🇸🇬'),
      CurrencyModel(code: 'MYR', name: 'Malaysian Ringgit', symbol: 'RM', flag: '🇲🇾'),
      CurrencyModel(code: 'THB', name: 'Thai Baht', symbol: '฿', flag: '🇹🇭'),
      CurrencyModel(code: 'KRW', name: 'South Korean Won', symbol: '₩', flag: '🇰🇷'),
      CurrencyModel(code: 'INR', name: 'Indian Rupee', symbol: '₹', flag: '🇮🇳'),
      CurrencyModel(code: 'SAR', name: 'Saudi Riyal', symbol: 'SR', flag: '🇸🇦'),
      CurrencyModel(code: 'AED', name: 'UAE Dirham', symbol: 'AED', flag: '🇦🇪'),
      CurrencyModel(code: 'BRL', name: 'Brazilian Real', symbol: 'R\$', flag: '🇧🇷'),
      CurrencyModel(code: 'MXN', name: 'Mexican Peso', symbol: 'Mex\$', flag: '🇲🇽'),
      CurrencyModel(code: 'ZAR', name: 'South African Rand', symbol: 'R', flag: '🇿🇦'),
      CurrencyModel(code: 'RUB', name: 'Russian Ruble', symbol: '₽', flag: '🇷🇺'),
    ];
  }
}