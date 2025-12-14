import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/currency_model.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Save favorite currencies
  static Future<void> saveFavoriteCurrencies(List<String> currencies) async {
    await _prefs.setStringList('favorite_currencies', currencies);
  }

  static List<String> getFavoriteCurrencies() {
    return _prefs.getStringList('favorite_currencies') ?? [];
  }

  // Save last used currencies
  static Future<void> saveLastUsedCurrencies(String from, String to) async {
    await _prefs.setString('last_from_currency', from);
    await _prefs.setString('last_to_currency', to);
  }

  static Map<String, String> getLastUsedCurrencies() {
    return {
      'from': _prefs.getString('last_from_currency') ?? 'USD',
      'to': _prefs.getString('last_to_currency') ?? 'IDR',
    };
  }

  // Save conversion history
  static Future<void> saveConversionHistory(ConversionHistory conversion) async {
    List<String> history = _prefs.getStringList('conversion_history') ?? [];
    history.insert(0, jsonEncode(conversion.toJson()));
    
    // Keep only last 50 conversions
    if (history.length > 50) {
      history = history.sublist(0, 50);
    }
    
    await _prefs.setStringList('conversion_history', history);
  }

  static List<ConversionHistory> getConversionHistory() {
    List<String> history = _prefs.getStringList('conversion_history') ?? [];
    return history
        .map((e) => ConversionHistory.fromJson(jsonDecode(e)))
        .toList();
  }

  static Future<void> clearConversionHistory() async {
    await _prefs.remove('conversion_history');
  }

  // Cache exchange rates
  static Future<void> cacheExchangeRates(
      String baseCurrency, Map<String, double> rates) async {
    await _prefs.setString('cached_rates_$baseCurrency', jsonEncode(rates));
    await _prefs.setInt(
        'cached_rates_timestamp_$baseCurrency', DateTime.now().millisecondsSinceEpoch);
  }

  static Map<String, double>? getCachedExchangeRates(String baseCurrency) {
    final cached = _prefs.getString('cached_rates_$baseCurrency');
    final timestamp = _prefs.getInt('cached_rates_timestamp_$baseCurrency');
    
    if (cached != null && timestamp != null) {
      // Cache valid for 1 hour
      if (DateTime.now().millisecondsSinceEpoch - timestamp < 3600000) {
        final Map<String, dynamic> decoded = jsonDecode(cached);
        return decoded.map((key, value) => MapEntry(key, value.toDouble()));
      }
    }
    return null;
  }

  // Save last amount
  static Future<void> saveLastAmount(double amount) async {
    await _prefs.setDouble('last_amount', amount);
  }

  static double? getLastAmount() {
    return _prefs.getDouble('last_amount');
  }

  // App settings
  static Future<void> saveAutoConvert(bool value) async {
    await _prefs.setBool('auto_convert', value);
  }

  static bool getAutoConvert() {
    return _prefs.getBool('auto_convert') ?? false;
  }
  // Onboarding
static Future<void> setOnboardingSeen() async {
  await _prefs.setBool('onboarding_seen', true);
}

static bool hasSeenOnboarding() {
  return _prefs.getBool('onboarding_seen') ?? false;
}
}