import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CurrencyManager(),
      child: const CurrencyApp(),
    ),
  );
}

class Currency {
  String name;
  String code;
  double rate;

  Currency({required this.name, required this.code, required this.rate});
}

class CurrencyManager extends ChangeNotifier {
  List<Currency> _currencies = [
    Currency(name: 'US Dollar', code: 'USD', rate: 1.0),
    Currency(name: 'Euro', code: 'EUR', rate: 0.92),
    Currency(name: 'Bulgarian Lev', code: 'BGN', rate: 1.80),
    Currency(name: 'British Pound', code: 'GBP', rate: 0.80),
    Currency(name: 'Japanese Yen', code: 'JPY', rate: 135.0),
    Currency(name: 'Swiss Franc', code: 'CHF', rate: 0.95),
  ];

  String _baseCode = 'USD';

  List<Currency> get currencies => _currencies;
  String get baseCode => _baseCode;

  void setBaseCurrency(String code) {
    _baseCode = code;
    notifyListeners();
  }

  void updateRate(String code, double newRate) {
    final currency = _currencies.firstWhere((c) => c.code == code);
    currency.rate = newRate;
    notifyListeners();
  }

  Currency getCurrency(String code) {
    return _currencies.firstWhere((c) => c.code == code);
  }
}

class CurrencyApp extends StatelessWidget {
  const CurrencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Currency Converter',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.indigo.shade50,
      ),
      home: const CurrencyHomePage(),
    );
  }
}

class CurrencyHomePage extends StatefulWidget {
  const CurrencyHomePage({super.key});

  @override
  State<CurrencyHomePage> createState() => _CurrencyHomePageState();
}

class _CurrencyHomePageState extends State<CurrencyHomePage> {
  final TextEditingController _amountController = TextEditingController(
    text: '1',
  );

  double convertAmount(double amount, Currency from, Currency to) {
    return amount * (to.rate / from.rate);
  }

  void _showEditDialog(BuildContext context, Currency currency) {
    final TextEditingController rateController = TextEditingController(
      text: currency.rate.toString(),
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Редактирай курс (${currency.code})'),
        content: TextField(
          controller: rateController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Нов курс спрямо базова валута',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отказ'),
          ),
          ElevatedButton(
            onPressed: () {
              final newRate = double.tryParse(rateController.text);
              if (newRate != null && newRate > 0) {
                Provider.of<CurrencyManager>(
                  context,
                  listen: false,
                ).updateRate(currency.code, newRate);
                Navigator.pop(context);
              }
            },
            child: const Text('Запази'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyManager = context.watch<CurrencyManager>();
    final currencies = currencyManager.currencies;
    final baseCurrency = currencyManager.getCurrency(currencyManager.baseCode);
    final amount = double.tryParse(_amountController.text) ?? 1.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Конвертор на валути'),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.indigo.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Сума за конвертиране',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: currencyManager.baseCode,
                    decoration: const InputDecoration(
                      labelText: 'Базова валута',
                      border: OutlineInputBorder(),
                    ),
                    items: currencies.map((c) {
                      return DropdownMenuItem(
                        value: c.code,
                        child: Text('${c.name} (${c.code})'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        currencyManager.setBaseCurrency(value);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: currencies.length,
                itemBuilder: (context, index) {
                  final c = currencies[index];
                  if (c.code == currencyManager.baseCode) {
                    return const SizedBox.shrink();
                  }

                  final converted = convertAmount(amount, baseCurrency, c);

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text('${c.name} (${c.code})'),
                      subtitle: Text('Курс: ${c.rate.toStringAsFixed(4)}'),
                      trailing: Text('${converted.toStringAsFixed(2)}'),
                      onTap: () => _showEditDialog(context, c),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
