import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../providers/currency_provider.dart';
import '../widgets/currency_input.dart';
import '../widgets/currency_selector.dart';
import '../widgets/result_card.dart';
import '../widgets/history_sheet.dart';
import '../services/storage_service.dart';

class CurrencyConverterScreen extends ConsumerStatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  ConsumerState<CurrencyConverterScreen> createState() => _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends ConsumerState<CurrencyConverterScreen> {
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load last amount
    final lastAmount = StorageService.getLastAmount();
    if (lastAmount != null) {
      _amountController.text = lastAmount.toString();
    }
  }

  void _convert() {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showError('Masukkan jumlah yang valid');
      return;
    }

    final selected = ref.read(selectedCurrenciesProvider);
    ref.read(conversionProvider.notifier).convert(
          amount: amount,
          from: selected['from']!,
          to: selected['to']!,
        );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const HistorySheet(),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(selectedCurrenciesProvider);
    final currencies = ref.watch(allCurrenciesProvider);
    final conversionState = ref.watch(conversionProvider);
    final autoConvert = ref.watch(autoConvertProvider);
    final exchangeRatesAsync = ref.watch(exchangeRatesProvider(selected['from'] ?? 'USD'));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Currency Converter Pro',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _showHistory,
            tooltip: 'Riwayat Konversi',
          ),
          IconButton(
            icon: Icon(autoConvert ? Icons.auto_awesome : Icons.auto_awesome_outlined),
            onPressed: () => ref.read(autoConvertProvider.notifier).toggle(),
            tooltip: 'Auto Convert',
          ),
        ],
      ),
      body: exchangeRatesAsync.when(
        loading: () => Center(
          child: SpinKitFadingCircle(
            color: Theme.of(context).primaryColor,
            size: 50,
          ),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: ${error.toString()}'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => ref.invalidate(exchangeRatesProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
        data: (rates) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info Update
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green[700], size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Data kurs terbaru • ${DateTime.fromMillisecondsSinceEpoch(rates.timestamp * 1000).hour}:${DateTime.fromMillisecondsSinceEpoch(rates.timestamp * 1000).minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Input
                CurrencyInput(
                  controller: _amountController,
                  onChanged: (value) {
                    if (autoConvert && value.isNotEmpty) {
                      _convert();
                    }
                  },
                ),
                const SizedBox(height: 20),

                // Currency Selection
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CurrencySelector(
                          label: 'Dari',
                          value: selected['from']!,
                          currencies: currencies,
                          onChanged: (value) {
                            ref.read(selectedCurrenciesProvider.notifier).setFromCurrency(value!);
                            ref.invalidate(exchangeRatesProvider);
                          },
                        ),
                        const SizedBox(height: 10),
                        IconButton(
                          onPressed: () {
                            ref.read(selectedCurrenciesProvider.notifier).swapCurrencies();
                            ref.invalidate(exchangeRatesProvider);
                          },
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.swap_vert, color: Colors.blue),
                          ),
                          iconSize: 32,
                        ),
                        const SizedBox(height: 10),
                        CurrencySelector(
                          label: 'Ke',
                          value: selected['to']!,
                          currencies: currencies,
                          onChanged: (value) {
                            ref.read(selectedCurrenciesProvider.notifier).setToCurrency(value!);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Convert Button
                ElevatedButton(
                  onPressed: conversionState.isLoading ? null : _convert,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 2,
                  ),
                  child: conversionState.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Konversi',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
                const SizedBox(height: 20),

                // Result
                if (conversionState.result != null)
                  ResultCard(
                    fromAmount: double.parse(_amountController.text),
                    fromCurrency: selected['from']!,
                    toAmount: conversionState.result!,
                    toCurrency: selected['to']!,
                    fromSymbol: currencies.firstWhere((c) => c.code == selected['from']).symbol,
                    toSymbol: currencies.firstWhere((c) => c.code == selected['to']).symbol,
                    exchangeRate: rates.rates[selected['to']]!,
                  ),

                if (conversionState.error != null)
                  Card(
                    color: Colors.red[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        conversionState.error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}