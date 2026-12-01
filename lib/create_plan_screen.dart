
import 'package:flutter/material.dart';
import 'database_helper.dart';

class CreatePlanScreen extends StatefulWidget {
  const CreatePlanScreen({super.key});

  @override
  State<CreatePlanScreen> createState() => _CreatePlanScreenState();
}

class _CreatePlanScreenState extends State<CreatePlanScreen> {
  List<Map<String, dynamic>> foodItems = [];

  final TextEditingController budgetController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  Map<int, int> selectedQuantities = {};

  @override
  void initState() {
    super.initState();
    loadFoodItems();
  }

  Future<void> loadFoodItems() async {
    final items = await DatabaseHelper.instance.getFoodItems();

    if (!mounted) return;

    setState(() {
      foodItems = items;
    });
  }

  int get totalCost {
    int total = 0;

    for (final item in foodItems) {
      final quantity = selectedQuantities[item['id']] ?? 0;
      total += (item['price_cents'] as int) * quantity;
    }

    return total;
  }

  int get budgetInCents {
    final budget = double.tryParse(budgetController.text) ?? 0;
    return (budget * 100).round();
  }

  Future<void> pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> savePlan() async {
    final budget = double.tryParse(budgetController.text);

    if (budget == null || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid budget.')),
      );
      return;
    }

    if (selectedQuantities.values.every((quantity) => quantity == 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one food item.')),
      );
      return;
    }

    if (totalCost > budgetInCents) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your total exceeds your budget.')),
      );
      return;
    }

    final orderDate =
        '${selectedDate.year.toString().padLeft(4, '0')}-'
        '${selectedDate.month.toString().padLeft(2, '0')}-'
        '${selectedDate.day.toString().padLeft(2, '0')}';

    await DatabaseHelper.instance.saveOrderPlan(
      orderDate: orderDate,
      targetBudget: budgetInCents,
      totalCost: totalCost,
      selectedQuantities: selectedQuantities,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Food plan saved successfully!')),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Food Plan'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: budgetController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Daily Budget (\$)',
                hintText: 'Enter your daily budget',
                prefixIcon: Icon(Icons.account_balance_wallet),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.calendar_month),
                const SizedBox(width: 10),
                Text(
                  'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: pickDate,
                  child: const Text('Choose Date'),
                ),
              ],
            ),
          ),
          const Divider(height: 30),
          const Text(
            'Select Your Food',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: foodItems.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: foodItems.length,
              itemBuilder: (context, index) {
                final item = foodItems[index];

                return Card(
                  child: ListTile(
                    title: Text(item['name']),
                    subtitle: Text(
                      '\$${(item['price_cents'] / 100).toStringAsFixed(2)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () {
                            final id = item['id'];

                            if ((selectedQuantities[id] ?? 0) > 0) {
                              setState(() {
                                selectedQuantities[id] =
                                    selectedQuantities[id]! - 1;
                              });
                            }
                          },
                        ),
                        Text('${selectedQuantities[item['id']] ?? 0}'),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () {
                            final id = item['id'];

                            setState(() {
                              selectedQuantities[id] =
                                  (selectedQuantities[id] ?? 0) + 1;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF292929),
            child: Column(
              children: [
                Text(
                  'Total: \$${(totalCost / 100).toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  budgetController.text.isEmpty
                      ? 'Enter your daily budget'
                      : totalCost > budgetInCents
                      ? 'You are over your budget!'
                      : 'You are within your budget!',
                  style: TextStyle(
                    fontSize: 16,
                    color: budgetController.text.isEmpty
                        ? Colors.white70
                        : totalCost > budgetInCents
                        ? Colors.red
                        : Colors.green,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: savePlan,
                    child: const Text('Save Food Plan'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
