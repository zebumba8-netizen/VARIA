import 'package:flutter/material.dart';

void main() {
  runApp(const VariaApp());
}

class VariaApp extends StatelessWidget {
  const VariaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VARIA',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.amber,
        appBarTheme: const AppBarTheme(backgroundColor: Colors.black, foregroundColor: Colors.white),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(backgroundColor: Colors.black, selectedItemColor: Colors.amber, unselectedItemColor: Colors.grey),
      ),
      home: const VariaHome(),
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
  List<Map<String, dynamic>> invoices = [];
  List<Map<String, dynamic>> members = [];
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> expenses = [];

  final List<String> currencies = [
    'ZAR', 'USD', 'EUR', 'GBP', 'JPY', 'CNY', 'INR', 'NGN', 'KES', 'GHS',
    'ZMW', 'BWP', 'LSL', 'SZL', 'NAD', 'MZN', 'AOA', 'MAD', 'DZD', 'TND',
    'EGP', 'ETB', 'UGX', 'TZS', 'RWF', 'BIF', 'DJF', 'SOS', 'ERN', 'SDG',
    'SSP', 'LYD', 'MUR', 'SCR', 'KMF', 'MGA', 'CVE', 'STN', 'XOF', 'XAF',
    'CDF', 'ZWL', 'AUD', 'CAD', 'NZD', 'SGD', 'HKD', 'TWD', 'KRW', 'RUB',
    'UAH', 'PLN', 'CZK', 'HUF', 'RON', 'BGN', 'HRK', 'SEK', 'NOK', 'DKK',
    'ISK', 'CHF', 'TRY', 'ILS', 'SAR', 'AED', 'QAR', 'KWD', 'BHD', 'YER',
    'JOD', 'LBP', 'IQD', 'IRR', 'AFN', 'PKR', 'BDT', 'LKR', 'NPR', 'BTN',
    'LAK', 'KHR', 'VND', 'PHP', 'IDR', 'MYR', 'THB', 'MNT', 'KZT', 'UZS',
    'KGS', 'TJS', 'AZN', 'AMD', 'GEL', 'BRL', 'MXN', 'ARS', 'CLP', 'COP',
    'PEN', 'VES', 'BOB', 'PYG', 'UYU', 'NIO', 'HNL', 'GTQ', 'CRC', 'PAB',
    'BSD', 'BBD', 'BZD', 'JMD', 'TTD', 'XCD', 'SRD', 'GYD', 'PGK', 'FJD',
    'VUV', 'WST', 'TOP', 'SBD', 'NPR', 'MMK', 'LKR', 'BND', 'SGD',
  ];

  final TextEditingController amountController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController buyController = TextEditingController();
  final TextEditingController sellController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController expenseNameController = TextEditingController();
  final TextEditingController expenseCategoryController = TextEditingController();

  double get profit => moneyIn - moneyOut;
  double get totalOwed {
    double total = 0;
    for (var inv in invoices) {
      if (inv['paid'] == false) total += inv['amount'] as double;
    }
    return total;
  }

  double get totalExpenses {
    double total = 0;
    for (var e in expenses) { total += e['amount'] as double; }
    return total;
  }

  List<String> get aiTips {
    List<String> tips = [];
    for (var p in products) {
      if ((p['qty'] as int) <= 3) {
        tips.add('LOW STOCK: ${p['name']} is almost finished (Qty: ${p['qty']}). Buy more before you lose sales!');
      }
      double buy = p['buy'] as double;
      double sell = p['sell'] as double;
      double margin = sell - buy;
      if (margin < buy * 0.2) {
        tips.add('PRICE TIP: ${p['name']} profit is too low. Try selling at $currency ${(sell + 5).toStringAsFixed(0)} instead of $currency ${sell.toStringAsFixed(0)} to make more.');
      }
    }
    for (var inv in invoices) {
      if (inv['paid'] == false) {
        tips.add('INVOICE REMINDER: ${inv['name']} still owes you $currency ${(inv['amount'] as double).toStringAsFixed(2)}. Send reminder on WhatsApp.');
      }
    }
    int unpaidMembers = members.where((m) => m['paid'] == false).length;
    if (unpaidMembers > 0) {
      tips.add('STOKVEL: $unpaidMembers member(s) have not paid yet. Send them a reminder today.');
    }
    if (moneyIn > 0 && profit < 0) {
      tips.add('BUSINESS COACH: You are spending more than you make. Profit is $currency ${profit.toStringAsFixed(2)}. Try to cut one expense this week.');
    } else if (moneyIn > 0 && profit > 0) {
      tips.add('BUSINESS COACH: Good job! Profit is $currency ${profit.toStringAsFixed(2)}. Keep it up!');
    }
    if (moneyIn == 0 && moneyOut == 0 && invoices.isEmpty && products.isEmpty) {
      tips.add('WELCOME TO VARIA AI: Add your first sale, invoice, or stock item and I will start giving you smart tips here every day.');
      tips.add('TIP: Tap + MONEY IN on HOME to record your first sale.');
    }
    if (tips.isEmpty) {
      tips.add('ALL GOOD: No problems found. Your business is running clean today.');
    }
    return tips;
  }

  void _clear() {
    amountController.clear();
    nameController.clear();
    buyController.clear();
    sellController.clear();
    qtyController.clear();
    expenseNameController.clear();
    expenseCategoryController.clear();
  }

  void _showMoneyDialog(bool isIn) {
    _clear();
    showDialog(context: context, builder: (context) => AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: Text(isIn ? 'Add Money In' : 'Add Money Out', style: const TextStyle(color: Colors.white)),
      content: TextField(controller: amountController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'e.g. 500', hintStyle: TextStyle(color: Colors.grey))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), onPressed: () {
          final double? amount = double.tryParse(amountController.text);
          if (amount == null) return;
          setState(() { if (isIn) { moneyIn += amount; } else { moneyOut += amount; } });
          Navigator.pop(context);
        }, child: const Text('Add', style: TextStyle(color: Colors.black))),
      ],
    ));
  }

  void _showInvoiceDialog() {
    _clear();
    showDialog(context: context, builder: (context) => AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: const Text('New Invoice', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Customer Name', hintStyle: TextStyle(color: Colors.grey))),
        TextField(controller: amountController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Amount e.g. 500', hintStyle: TextStyle(color: Colors.grey))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), onPressed: () {
          final double? amount = double.tryParse(amountController.text);
          if (nameController.text.isEmpty || amount == null) return;
          setState(() { invoices.add({'name': nameController.text, 'amount': amount, 'paid': false}); });
          Navigator.pop(context);
        }, child: const Text('Create', style: TextStyle(color: Colors.black))),
      ],
    ));
  }

  void _showMemberDialog() {
    _clear();
    showDialog(context: context, builder: (context) => AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: const Text('Add Member', style: TextStyle(color: Colors.white)),
      content: TextField(controller: nameController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Member Name', hintStyle: TextStyle(color: Colors.grey))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), onPressed: () {
          if (nameController.text.isEmpty) return;
          setState(() { members.add({'name': nameController.text, 'paid': false}); });
          Navigator.pop(context);
        }, child: const Text('Add', style: TextStyle(color: Colors.black))),
      ],
    ));
  }

  void _showStockDialog() {
    _clear();
    showDialog(context: context, builder: (context) => AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: const Text('Add Stock', style: TextStyle(color: Colors.white)),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Product Name', hintStyle: TextStyle(color: Colors.grey))),
        TextField(controller: buyController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Buy Price', hintStyle: TextStyle(color: Colors.grey))),
        TextField(controller: sellController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Sell Price', hintStyle: TextStyle(color: Colors.grey))),
        TextField(controller: qtyController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Quantity', hintStyle: TextStyle(color: Colors.grey))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), onPressed: () {
          final double? buy = double.tryParse(buyController.text);
          final double? sell = double.tryParse(sellController.text);
          final int? qty = int.tryParse(qtyController.text);
          if (nameController.text.isEmpty || buy == null || sell == null || qty == null) return;
          setState(() { products.add({'name': nameController.text, 'buy': buy, 'sell': sell, 'qty': qty}); });
          Navigator.pop(context);
        }, child: const Text('Add', style: TextStyle(color: Colors.black))),
      ],
    ));
  }

  void _showExpenseDialog() {
    _clear();
    showDialog(context: context, builder: (context) => AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: const Text('Add Expense', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: expenseNameController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'What did you spend on? e.g. Transport', hintStyle: TextStyle(color: Colors.grey))),
        TextField(controller: expenseCategoryController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Category: Stock / Transport / Airtime / Food', hintStyle: TextStyle(color: Colors.grey))),
        TextField(controller: amountController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Amount', hintStyle: TextStyle(color: Colors.grey))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), onPressed: () {
          final double? amount = double.tryParse(amountController.text);
          if (expenseNameController.text.isEmpty || amount == null) return;
          setState(() { expenses.add({'name': expenseNameController.text, 'category': expenseCategoryController.text.isEmpty ? 'Other' : expenseCategoryController.text, 'amount': amount}); moneyOut += amount; });
          Navigator.pop(context);
        }, child: const Text('Add', style: TextStyle(color: Colors.black))),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VARIA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
        actions: [
          DropdownButton<String>(
            value: currency, dropdownColor: Colors.black, underline: const SizedBox(),
            icon: const Icon(Icons.attach_money, color: Colors.amber),
            items: currencies.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(color: Colors.white)))).toList(),
            onChanged: (v) { if (v != null) { setState(() { currency = v; }); } },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: index == 0 ? null : FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: () {
          if (index == 1) { _showInvoiceDialog(); }
          if (index == 2) { _showMemberDialog(); }
          if (index == 3) { _showStockDialog(); }
          if (index == 5) { _showExpenseDialog(); }
        },
        child: const Icon(Icons.add, color: Colors.black),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index, onTap: (i) { setState(() { index = i; }); }, type: BottomNavigationBarType.fixed,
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

  Widget _buildBody() {
    if (index == 0) { return _buildDashboard(); }
    if (index == 1) { return _buildInvoices(); }
    if (index == 2) { return _buildStokvel(); }
    if (index == 3) { return _buildStock(); }
    if (index == 4) { return _buildAITips(); }
    return _buildReports();
  }

  Widget _buildDashboard() {
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Today - Money In', style: TextStyle(color: Colors.black.withOpacity(0.7))),
        const SizedBox(height: 6),
        Text('$currency ${moneyIn.toStringAsFixed(2)}', style: const TextStyle(color: Colors.black, fontSize: 32, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Profit: $currency ${profit.toStringAsFixed(2)} | Owed: $currency ${totalOwed.toStringAsFixed(2)}', style: const TextStyle(color: Colors.black)),
      ])),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, padding: const EdgeInsets.all(16)), onPressed: () { _showMoneyDialog(true); }, child: const Text('+ MONEY IN', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)))),
        const SizedBox(width: 12),
        Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.white, padding: const EdgeInsets.all(16)), onPressed: () { _showMoneyDialog(false); }, child: const Text('- MONEY OUT', style: TextStyle