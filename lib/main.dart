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
  String currency = 'R (ZAR)';
  double moneyIn = 0;
  double moneyOut = 0;
  List<Map<String, dynamic>> invoices = [];
  List<Map<String, dynamic>> members = [];
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> expenses = [];

  final List<String> currencies = [
    'R (ZAR)', '\$ (USD)', '€ (EUR)', '£ (GBP)', '¥ (JPY)', '¥ (CNY)',
    '₹ (INR)', '₦ (NGN)', 'KSh (KES)', '₵ (GHS)', 'K (ZMW)', 'P (BWP)',
    'M (LSL)', 'E (SZL)', 'N\$ (NAD)', 'MZN (MZN)', 'Kz (AOA)', 'MAD (MAD)',
    'DZD (DZD)', 'TND (TND)', 'EGP (EGP)', 'ETB (ETB)', 'UGX (UGX)',
    'TZS (TZS)', 'RWF (RWF)', 'BIF (BIF)', 'DJF (DJF)', 'SOS (SOS)',
    'ERN (ERN)', 'SDG (SDG)', 'SSP (SSP)', 'LYD (LYD)', 'MUR (MUR)',
    'SCR (SCR)', 'KMF (KMF)', 'MGA (MGA)', 'CVE (CVE)', 'STN (STN)',
    'XOF (XOF)', 'XAF (XAF)', 'CDF (CDF)', 'ZWL (ZWL)',
    'A\$ (AUD)', 'C\$ (CAD)', 'NZ\$ (NZD)', 'S\$ (SGD)', 'HK\$ (HKD)',
    'NT\$ (TWD)', '₩ (KRW)', '₽ (RUB)', '₴ (UAH)', 'zł (PLN)',
    'Kč (CZK)', 'Ft (HUF)', 'lei (RON)', 'лв (BGN)', 'kn (HRK)',
    'kr (SEK)', 'kr (NOK)', 'kr (DKK)', 'kr (ISK)', 'CHF (CHF)',
    '₺ (TRY)', '₪ (ILS)', '﷼ (SAR)', 'AED (AED)', '﷼ (QAR)',
    'KWD (KWD)', 'BHD (BHD)', '﷼ (YER)', 'JOD (JOD)', 'LBP (LBP)',
    'IQD (IQD)', 'IRR (IRR)', '؋ (AFN)', '₨ (PKR)', '৳ (BDT)', '₨ (LKR)',
    '₨ (NPR)', 'Nu (BTN)', '₭ (LAK)', '៛ (KHR)', '₫ (VND)', '₱ (PHP)',
    'Rp (IDR)', 'RM (MYR)', '฿ (THB)', '₮ (MNT)', '₸ (KZT)', 'UZS (UZS)',
    'KGS (KGS)', 'TJS (TJS)', '₼ (AZN)', '֏ (AMD)', '₾ (GEL)',
    'R\$ (BRL)', 'Mex\$ (MXN)', 'ARS (ARS)', 'CLP (CLP)', 'COP (COP)',
    'PEN (PEN)', 'VES (VES)', 'BOB (BOB)', '₲ (PYG)', 'UYU (UYU)',
    'NIO (NIO)', 'HNL (HNL)', 'GTQ (GTQ)', 'CRC (CRC)', 'PAB (PAB)',
    'BSD (BSD)', 'BBD (BBD)', 'BZD (BZD)', 'JMD (JMD)', 'TTD (TTD)',
    'XCD (XCD)', 'SRD (SRD)', 'GYD (GYD)', 'PGK (PGK)', 'FJD (FJD)',
    'VUV (VUV)', 'WST (WST)', 'TOP (TOP)',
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
        tips.add('INVOICE REMINDER: ${inv['name']} still owes you $currency ${(inv['amount'] as double).toStringAsFixed(2)}. Send: "Hi ${inv['name']}, just a reminder you owe $currency ${(inv['amount'] as double).toStringAsFixed(2)} for VARIA. Thanks!"');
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
    amountController.clear(); nameController.clear(); buyController.clear(); sellController.clear(); qtyController.clear(); expenseNameController.clear(); expenseCategoryController.clear();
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
          setState(() { if (isIn) moneyIn += amount; else moneyOut += amount; });
          Navigator.pop(context);
        }, child: const Text('Add', style: TextStyle(color: Colors.black))),
      ],
    ));
  }

  void _showInvoiceDialog() {
    _clear();
    showDialog(context: context, builder: