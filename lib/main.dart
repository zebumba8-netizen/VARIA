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
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.black,
          selectedItemColor: Colors.amber,
          unselectedItemColor: Colors.grey,
        ),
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
  String currency = 'R';
  double moneyIn = 0;
  double moneyOut = 0;
  List<Map<String, dynamic>> invoices = [];
  List<Map<String, dynamic>> members = [];
  List<Map<String, dynamic>> products = [];

  final List<String> currencies = ['R', '\$', '€', '£', '₦', 'KSh'];
  final TextEditingController amountController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController buyController = TextEditingController();
  final TextEditingController sellController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();

  double get profit => moneyIn - moneyOut;

  double get totalOwed {
    double total = 0;
    for (var inv in invoices) {
      if (inv['paid'] == false) total += inv['amount'] as double;
    }
    return total;
  }

  void _clearControllers() {
    amountController.clear();
    nameController.clear();
    buyController.clear();
    sellController.clear();
    qtyController.clear();
  }

  void _showMoneyDialog(bool isIn) {
    _clearControllers();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: Text(isIn ? 'Add Money In' : 'Add Money Out',
            style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'e.g. 500',
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            onPressed: () {
              final double? amount = double.tryParse(amountController.text);
              if (amount == null) return;
              setState(() {
                if (isIn) {
                  moneyIn += amount;
                } else {
                  moneyOut += amount;
                }
              });
              Navigator.pop(context);
            },
            child: const Text('Add', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void _showInvoiceDialog() {
    _clearControllers();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text('New Invoice', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Customer Name',
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Amount e.g. 500',
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            onPressed: () {
              final double? amount = double.tryParse(amountController.text);
              if (nameController.text.isEmpty || amount == null) return;
              setState(() {
                invoices.add({
                  'name': nameController.text,
                  'amount': amount,
                  'paid': false,
                });
              });
              Navigator.pop(context);
            },
            child: const Text('Create', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void _showMemberDialog() {
    _clearControllers();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text('Add Member', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: nameController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Member Name',
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            onPressed: () {
              if (nameController.text.isEmpty) return;
              setState(() {
                members.add({'name': nameController.text, 'paid': false});
              });
              Navigator.pop(context);
            },
            child: const Text('Add', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void _showStockDialog() {
    _clearControllers();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text('Add Stock', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Product Name', hintStyle: TextStyle(color: Colors.grey))),
              TextField(controller: buyController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Buy Price', hintStyle: TextStyle(color: Colors.grey))),
              TextField(controller: sellController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Sell Price', hintStyle: TextStyle(color: Colors.grey))),
              TextField(controller: qtyController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Quantity', hintStyle: TextStyle(color: Colors.grey))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            onPressed: () {
              final double? buy = double.tryParse(buyController.text);
              final double? sell = double.tryParse(sellController.text);
              final int? qty = int.tryParse(qtyController.text);
              if (nameController.text.isEmpty || buy == null || sell == null || qty == null) return;
              setState(() {
                products.add({'name': nameController.text, 'buy': buy, 'sell': sell, 'qty': qty});
              });
              Navigator.pop(context);
            },
            child: const Text('Add', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VARIA',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
        actions: [
          DropdownButton<String>(
            value: currency,
            dropdownColor: Colors.black,
            underline: const SizedBox(),
            icon: const Icon(Icons.attach_money, color: Colors.amber),
            items: currencies
                .map((c) => DropdownMenuItem(
                      value: c,
                      child: Text(c, style: const TextStyle(color: Colors.white)),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => currency = v);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: index == 0
          ? null
          : FloatingActionButton(
              backgroundColor: Colors.amber,
              onPressed: () {
                if (index == 1) _showInvoiceDialog();
                if (index == 2) _showMemberDialog();
                if (index == 3) _showStockDialog();
              },
              child: const Icon(Icons.add, color: Colors.black),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'HOME'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'INVOICES'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'STOKVEL'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'STOCK'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (index == 0) return _buildDashboard();
    if (index == 1) return _buildInvoices();
    if (index == 2) return _buildStokvel();
    return _buildStock();
  }

  Widget _buildDashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Today - Money In', style: TextStyle(color: Colors.black.withOpacity(0.7))),
              const SizedBox(height: 6),
              Text('$currency ${moneyIn.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.black, fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Profit: $currency ${profit.toStringAsFixed(2)} | Owed: $currency ${totalOwed.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.black)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, padding: const EdgeInsets.all(16)),
                onPressed: () => _showMoneyDialog(true),
                child: const Text('+ MONEY IN', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, padding: const EdgeInsets.all(16)),
                onPressed: () => _showMoneyDialog(false),
                child: const Text('- MONEY OUT', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Today Summary', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Money In: $currency ${moneyIn.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
              Text('Money Out: $currency ${moneyOut.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
              Text('Profit: $currency ${profit.toStringAsFixed(2)}', style: const TextStyle(color: Colors.amber)),
              Text('Owed To You: $currency ${totalOwed.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInvoices() {
    if (invoices.isEmpty) {
      return const Center(child: Text('No invoices yet\nTap + to create one', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 16)));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(12)),
          child: Text('Total Owed To You: $currency ${totalOwed.toStringAsFixed(2)}', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 12),
        ...invoices.map((inv) {
          return Card(
            color: Colors.grey.shade900,
            child: ListTile(
              title: Text(inv['name'], style: const TextStyle(color: Colors.white)),
              subtitle: Text('$currency ${(inv['amount'] as double).toStringAsFixed(2)} - ${inv['paid'] ? 'PAID' : 'UNPAID'}',
                  style: TextStyle(color: inv['paid'] ? Colors.green : Colors.amber)),
              trailing: IconButton(
                icon: Icon(inv['paid'] ? Icons.check_circle : Icons.circle_outlined, color: inv['paid'] ? Colors.green : Colors.grey),
                onPressed: () => setState(() => inv['paid'] = !(inv['paid'] as bool)),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStokvel() {
    int paidCount = members.where((m) => m['paid'] == true).length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Stokvel / Savings Circle', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text('Paid: $paidCount / ${members.length} members', style: const TextStyle(color: Colors.black)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...members.map((m) {
          return Card(
            color: Colors.grey.shade900,
            child: ListTile(
              title: Text(m['name'], style: const TextStyle(color: Colors.white)),
              subtitle: Text(m['paid'] ? 'PAID' : 'NOT PAID', style: TextStyle(color: m['paid'] ? Colors.green : Colors.red)),
              trailing: IconButton(
                icon: Icon(m['paid'] ? Icons.check_circle : Icons.circle_outlined, color: m['paid'] ? Colors.green : Colors.grey),
                onPressed: () => setState(() => m['paid'] = !(m['paid'] as bool)),
              ),
            ),
          );
        }),
        if (members.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('No members yet\nTap + to add member', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ),
      ],
    );
  }

  Widget _buildStock() {
    if (products.isEmpty) {
      return const Center(child: Text('No stock yet\nTap + to add product', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      itemBuilder: (context, i) {
        final p = products[i];
        final double profitItem = (p['sell'] as double) - (p['buy'] as double);
        final bool low = (p['qty'] as int) <= 3;
        return Card(
          color: Colors.grey.shade900,
          child: ListTile(
            title: Text(p['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text('Buy: $currency ${p['buy']} | Sell: $currency ${p['sell']} | Profit: $currency $profitItem', style: const TextStyle(color: Colors.grey)),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: low ? Colors.red : Colors.amber, borderRadius: BorderRadius.circular(20)),
              child: Text('Qty: ${p['qty']} ${low ? '- LOW!' : ''}', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
        );
      },
    );
  }
}