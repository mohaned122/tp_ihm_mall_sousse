import 'package:flutter/material.dart';
import 'package:mall_app/pages/mall_map.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class Purchase {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String status;

  Purchase({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.status,
  });
}

class _MyHomePageState extends State<MyHomePage> {
  final List<Purchase> _purchases = [
    Purchase(id: 'TCK1001', title: 'Zara - Blue Jeans', amount: 49.99, date: DateTime.now().subtract(const Duration(days: 2)), status: 'Delivered'),
    Purchase(id: 'TCK1002', title: 'Nike - Running Shoes', amount: 89.00, date: DateTime.now().subtract(const Duration(days: 8)), status: 'Delivered'),
    Purchase(id: 'TCK1003', title: 'Mango - T-Shirt', amount: 25.5, date: DateTime.now().subtract(const Duration(days: 15)), status: 'Returned'),
  ];

  double get _totalSpent => _purchases.fold(0.0, (s, p) => s + p.amount);

  String _levelFor(double total) {
    if (total >= 500) return 'Gold';
    if (total >= 100) return 'Silver';
    return 'Bronze';
  }

  double _progressToNext(double total) {
    if (total >= 500) return 1.0;
    if (total >= 100) return (total - 100) / (500 - 100);
    return total / 100;
  }

  void _addDemoPurchase() {
    final now = DateTime.now();
    final newPurchase = Purchase(
      id: 'TCK${1000 + _purchases.length + 1}',
      title: 'Demo Item ${_purchases.length + 1}',
      amount: 29.99 + _purchases.length * 5,
      date: now,
      status: 'Processing',
    );
    setState(() {
      _purchases.insert(0, newPurchase);
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added ${newPurchase.title}')));
  }

  void _openTicket(Purchase p) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Ticket ${p.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Amount: ${p.amount.toStringAsFixed(2)} TND'),
            const SizedBox(height: 6),
            Text('Status: ${p.status}'),
            const SizedBox(height: 6),
            Text('Date: ${p.date.toLocal().toString().split(' ')[0]}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _totalSpent;
    final level = _levelFor(total);
    final progress = _progressToNext(total).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => showModalBottomSheet(
              context: context,
              builder: (_) => _buildProfileSheet(context, total, level, progress),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.store_mall_directory),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MallMapPage())
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(total, level, progress),
            const SizedBox(height: 20),
            const Text('Your Tickets', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            if (_purchases.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: const [Icon(Icons.receipt_long, size: 48, color: Colors.grey), SizedBox(height: 8), Text('No tickets yet')],
                  ),
                ),
              )
            else
              ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: _purchases.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final p = _purchases[i];
                  return ListTile(
                    onTap: () => _openTicket(p),
                    leading: CircleAvatar(child: Text(p.title.isNotEmpty ? p.title[0] : '?')),
                    title: Text(p.title),
                    subtitle: Text('${p.date.toLocal().toString().split(' ')[0]} • ${p.status}'),
                    trailing: Text('${p.amount.toStringAsFixed(2)} TND', style: const TextStyle(fontWeight: FontWeight.bold)),
                  );
                },
              ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => showModalBottomSheet(context: context, builder: (_) => _buildProfileSheet(context, total, level, progress)),
                icon: const Icon(Icons.account_circle),
                label: const Text('Open Profile'),
              ),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addDemoPurchase,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Add demo purchase'),
      ),
    );
  }

  Widget _buildProfileHeader(double total, String level, double progress) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(radius: 36, backgroundColor: Colors.blue.shade50, child: const Icon(Icons.person, size: 36, color: Colors.blue)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('John Doe', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('john.doe@example.com', style: TextStyle(color: Colors.grey.shade700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Chip(label: Text(level), backgroundColor: _colorForLevel(level)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LinearProgressIndicator(value: progress, minHeight: 8),
                            const SizedBox(height: 6),
                            Text('Total spent: ${total.toStringAsFixed(2)} TND', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Color _colorForLevel(String level) {
    switch (level) {
      case 'Gold':
        return Colors.amber.shade700;
      case 'Silver':
        return Colors.blueGrey.shade300;
      default:
        return Colors.brown.shade300;
    }
  }

  Widget _buildProfileSheet(BuildContext context, double total, String level, double progress) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 30, child: Icon(Icons.person)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('John Doe', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text('Member since 2023', style: TextStyle(color: Colors.grey.shade600)),
                ],
              )
            ],
          ),
          const SizedBox(height: 12),
          Text('Level: $level', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress, minHeight: 10),
          const SizedBox(height: 8),
          Text('Total spent: ${total.toStringAsFixed(2)} TND'),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton.icon(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close), label: const Text('Close')),
              const SizedBox(width: 8),
              ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.redeem), label: const Text('Rewards')),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
