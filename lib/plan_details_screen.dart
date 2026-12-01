
import 'package:flutter/material.dart';
import 'database_helper.dart';

class PlanDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> plan;

  const PlanDetailsScreen({
    super.key,
    required this.plan,
  });

  @override
  State<PlanDetailsScreen> createState() => _PlanDetailsScreenState();
}

class _PlanDetailsScreenState extends State<PlanDetailsScreen> {
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  Future<void> loadItems() async {
    final savedItems = await DatabaseHelper.instance.getOrderPlanItems(
      widget.plan['id'],
    );

    if (!mounted) return;

    setState(() {
      items = savedItems;
    });
  }

  String formatDate(String date) {
    final parts = date.split('-');
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan Details'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            color: const Color(0xFF292929),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Date: ${formatDate(widget.plan['order_date'])}',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Daily Budget: \$${(widget.plan['target_budget'] / 100).toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total Cost: \$${(widget.plan['total_cost'] / 100).toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFFFFB300),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Food Items',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('No food items found.'))
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final quantity = item['quantity'] as int;
                final price = item['price_cents'] as int;
                final subtotal = price * quantity;

                return Card(
                  color: const Color(0xFF292929),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const Icon(
                      Icons.fastfood,
                      color: Color(0xFFE53935),
                    ),
                    title: Text(item['name']),
                    subtitle: Text(
                      '${item['category']} • Quantity: $quantity',
                    ),
                    trailing: Text(
                      '\$${(subtotal / 100).toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFFFFB300),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
