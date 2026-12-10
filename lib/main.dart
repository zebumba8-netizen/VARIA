import 'package:flutter/material.dart';

void main() {
  runApp(const VariaApp());
}

class VariaApp extends StatelessWidget {
  const VariaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VARIA',
      home: VariaHome(),
    );
  }
}

class VariaHome extends StatefulWidget {
  const VariaHome({super.key});
  @override
  State<VariaHome> createState() => _VariaHomeState();
}

class _VariaHomeState extends State<VariaHome> {
  int index = 0;
  String currency = 'ZAR';
  double moneyIn = 0;
  double moneyOut = 0;

  List<String> currencies = [
    'ZAR','USD','EUR','GBP','JPY','CNY','INR','NGN','KES','GHS',
    'ZMW','BWP','AUD','CAD','NZD','SGD','HKD','KRW','RUB','BRL',
    'MXN','ARS','CLP','COP','PEN','PHP','IDR','MYR','THB','TRY',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('VARIA'),
        actions: [
          DropdownButton<String>(
            value: currency,
            dropdownColor: Colors.black,
            underline: const SizedBox(),
            items: currencies.map((c) {
              return DropdownMenuItem(value: c, child: Text(c));
            }).toList(),
            onChanged: (v) {
              if (v != null) {
                setState(() {
                  currency = v;
                });
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$currency ${moneyIn.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.amber, fontSize: 32),
            ),
            const SizedBox(height: 10),
            Text(
              'Profit: $currency ${(moneyIn - moneyOut).toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  moneyIn += 100;
                });
              },
              child: const Text('Add 100 Money In'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        onTap: (i) {
          setState(() {
            index = i;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'HOME'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'INVOICES'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'STOKVEL'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'STOCK'),
          BottomNavigationBarItem(icon: Icon(Icons.smart_toy), label: 'AI TIPS'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'REPORTS'),
        ],
      ),
    );
  }
}