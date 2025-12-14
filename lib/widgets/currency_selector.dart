import 'package:flutter/material.dart';
import '../models/currency_model.dart';

class CurrencySelector extends StatelessWidget {
  final String label;
  final String value;
  final List<CurrencyModel> currencies;
  final Function(String?)? onChanged;

  const CurrencySelector({
    super.key,
    required this.label,
    required this.value,
    required this.currencies,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            '$label:',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: DropdownButtonFormField<String>(
            value: value,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              filled: true,
              fillColor: Colors.white,
            ),
            isExpanded: true,
            items: currencies.map((currency) {
              return DropdownMenuItem<String>(
                value: currency.code,
                child: Row(
                  children: [
                    Text(currency.flag, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(currency.code, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                            currency.name,
                            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}