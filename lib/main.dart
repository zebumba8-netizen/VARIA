import 'package:flutter/material.dart';
void main() { runApp(const VariaApp()); }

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
    'ZAR','USD','EUR','GBP','JPY','CNY','INR','NGN','KES','GHS',
    'ZMW','BWP','LSL','SZL','NAD','MZN','AOA','MAD','DZD','TND',
    'EGP','ETB','UGX','TZS','RWF','BIF','DJF','SOS','ERN','SDG',
    'SSP','LYD','MUR','SCR','KMF','MGA','CVE','STN','XOF','XAF',
    'CDF','ZWL','AUD','CAD','NZD','SGD','HKD','TWD','KRW','RUB',
    'UAH','PLN','CZK','HUF','RON','BGN','HRK','SEK','NOK','DKK',
    'ISK','CHF','TRY','ILS','SAR','AED','QAR','KWD','BHD','YER',
    'JOD','LBP','IQD','IRR','AFN','PKR','BDT','LKR','NPR','BTN',
    'LAK','KHR','VND','PHP','IDR','MYR','THB','MNT','KZT','UZS',
    'KGS','TJS','AZN','AMD','GEL','BRL','MXN','ARS','CLP','COP',
    'PEN','VES','BOB','PYG','UYU','NIO','HNL','GTQ','CRC','PAB',
    'BSD','BBD','BZD','JMD','TTD','XCD','SRD','GYD','PGK','FJD',
    'VUV','WST','TOP','SBD','MMK','BND',
  ];

  final TextEditingController amountC = TextEditingController();
  final TextEditingController nameC = TextEditingController();
  final TextEditingController buyC = TextEditingController();
  final TextEditingController sellC = TextEditingController();
  final TextEditingController qtyC = TextEditingController();
  final TextEditingController expNameC = TextEditingController();
  final TextEditingController expCatC = TextEditingController();

  double get profit => moneyIn - moneyOut;
  double get totalOwed {
    double t = 0;
    for (var i in invoices) { if (i['paid'] == false) t += i['amount'] as double; }
    return t;
  }
  double get totalExp {
    double t = 0;
    for (var e in expenses) { t += e['amount'] as double; }
    return t;
  }

  List<String> get aiTips {
    List<String> tips = [];
    for (var p in products) {
      if ((p['qty'] as int) <= 3) {
        tips.add('LOW STOCK: ${p['name']} Qty ${p['qty']}. Buy more now!');
      }
      double b = p['buy'] as double;
      double s = p['sell'] as double;
      if ((s - b) < b * 0.2) {
        tips.add('PRICE TIP: ${p['name']} profit low. Try $currency ${(s + 5).toStringAsFixed(0)}');
      }
    }
    for (var inv in invoices) {
      if (inv['paid'] == false) {
        tips.add('INVOICE: ${inv['name']} owes $currency ${(inv['amount'] as double).toStringAsFixed(2)}. Send WhatsApp reminder.');
      }
    }
    int unpaid = members.where((m) => m['paid'] == false).length;
    if (unpaid > 0) tips.add('STOKVEL: $unpaid member(s) not paid yet.');
    if (moneyIn > 0 && profit < 0) tips.add('COACH: Spending more than making. Profit $currency ${profit.toStringAsFixed(2)}');
    if (moneyIn > 0 && profit > 0) tips.add('COACH: Good job! Profit $currency ${profit.toStringAsFixed(2)}');
    if (moneyIn == 0 && products.isEmpty && invoices.isEmpty) {
      tips.add('WELCOME TO VARIA AI: Add a sale or stock and I will give tips here.');
    }
    if (tips.isEmpty) tips.add('ALL GOOD: No problems today.');
    return tips;
  }

  void _clear() {
    amountC.clear(); nameC.clear(); buyC.clear(); sellC.clear(); qtyC.clear(); expNameC.clear(); expCatC.clear();
  }

  void _money(bool isIn) {
    _clear();
    showDialog(context: context, builder: (c) => AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: Text(isIn ? 'Add Money In' : 'Add Money Out', style: const TextStyle(color: Colors.white)),
      content: TextField(controller: amountC, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), onPressed: () {
          double? a = double.tryParse(amountC.text);
          if (a == null) return;
          setState(() { if (isIn) moneyIn += a; else moneyOut += a; });
          Navigator.pop(context);
        }, child: const Text('Add', style: TextStyle(color: Colors.black))),
      ],
    ));
  }

  void _invoice() {
    _clear();
    showDialog(context: context, builder: (c) => AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: const Text('New Invoice', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameC, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Customer Name')),
        TextField(controller: amountC, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Amount')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), onPressed: () {
          double? a = double.tryParse(amountC.text);
          if (nameC.text.isEmpty || a == null) return;
          setState(() { invoices.add({'name': nameC.text, 'amount': a, 'paid': false}); });
          Navigator.pop(context);
        }, child: const Text('Create', style: TextStyle(color: Colors.black))),
      ],
    ));
  }

  void _member() {
    _clear();
    showDialog(context: context, builder: (c) => AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: const Text('Add Member', style: TextStyle