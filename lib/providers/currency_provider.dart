import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/currency_model.dart';
import '../services/currency_service.dart';
import '../services/storage_service.dart';

// Currency Service Provider
final currencyServiceProvider = Provider((ref) => CurrencyService());

// All Currencies Provider
final allCurrenciesProvider = Provider((ref) {
  final service = ref.watch(currencyServiceProvider);
  return service.getAllCurrencies();
});

// Selected Currencies Provider
class SelectedCurrenciesNotifier extends StateNotifier<Map<String, String>> {
  SelectedCurrenciesNotifier() : super({}) {
    _loadLastUsed();
  }

  void _loadLastUsed() {
    final lastUsed = StorageService.getLastUsedCurrencies();
    state = lastUsed;
  }

  void setFromCurrency(String currency) {
    state = {...state, 'from': currency};
    StorageService.saveLastUsedCurrencies(state['from']!, state['to']!);
  }

  void setToCurrency(String currency) {
    state = {...state, 'to': currency};
    StorageService.saveLastUsedCurrencies(state['from']!, state['to']!);
  }

  void swapCurrencies() {
    state = {
      'from': state['to']!,
      'to': state['from']!,
    };
    StorageService.saveLastUsedCurrencies(state['from']!, state['to']!);
  }
}

final selectedCurrenciesProvider =
    StateNotifierProvider<SelectedCurrenciesNotifier, Map<String, String>>((ref) {
  return SelectedCurrenciesNotifier();
});

// Exchange Rates Provider
final exchangeRatesProvider = FutureProvider.family<ExchangeRateResponse, String>((ref, baseCurrency) async {
  final service = ref.watch(currencyServiceProvider);
  return await service.getExchangeRates(baseCurrency);
});

// Conversion Result Provider
class ConversionState {
  final double? result;
  final bool isLoading;
  final String? error;

  ConversionState({
    this.result,
    this.isLoading = false,
    this.error,
  });

  ConversionState copyWith({
    double? result,
    bool? isLoading,
    String? error,
  }) {
    return ConversionState(
      result: result ?? this.result,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ConversionNotifier extends StateNotifier<ConversionState> {
  final Ref ref;

  ConversionNotifier(this.ref) : super(ConversionState());

  Future<void> convert({
    required double amount,
    required String from,
    required String to,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final service = ref.read(currencyServiceProvider);
      final result = await service.convertCurrency(
        from: from,
        to: to,
        amount: amount,
      );

      state = state.copyWith(result: result, isLoading: false);

      // Get the rate
      final rates = await service.getExchangeRates(from);
      final rate = rates.rates[to]!;

      // Save to history
      final history = ConversionHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        amount: amount,
        fromCurrency: from,
        toCurrency: to,
        result: result,
        rate: rate,
        timestamp: DateTime.now(),
      );

      await StorageService.saveConversionHistory(history);
      await StorageService.saveLastAmount(amount);

      // Refresh history
      ref.invalidate(conversionHistoryProvider);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = ConversionState();
  }
}

final conversionProvider = StateNotifierProvider<ConversionNotifier, ConversionState>((ref) {
  return ConversionNotifier(ref);
});

// Conversion History Provider
final conversionHistoryProvider = StateNotifierProvider<ConversionHistoryNotifier, List<ConversionHistory>>((ref) {
  return ConversionHistoryNotifier();
});

class ConversionHistoryNotifier extends StateNotifier<List<ConversionHistory>> {
  ConversionHistoryNotifier() : super([]) {
    _loadHistory();
  }

  void _loadHistory() {
    state = StorageService.getConversionHistory();
  }

  Future<void> clearHistory() async {
    await StorageService.clearConversionHistory();
    state = [];
  }

  void refresh() {
    _loadHistory();
  }
}

// Auto Convert Setting Provider
final autoConvertProvider = StateNotifierProvider<AutoConvertNotifier, bool>((ref) {
  return AutoConvertNotifier();
});

class AutoConvertNotifier extends StateNotifier<bool> {
  AutoConvertNotifier() : super(false) {
    state = StorageService.getAutoConvert();
  }

  void toggle() {
    state = !state;
    StorageService.saveAutoConvert(state);
  }
}