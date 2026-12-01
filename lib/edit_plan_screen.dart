
import 'package:flutter/material.dart';
import 'database_helper.dart';

class EditPlanScreen extends StatefulWidget {
  final Map<String, dynamic> plan;

  const EditPlanScreen({
    super.key,
    required this.plan,
  });

  @override
  State<EditPlanScreen> createState() => _EditPlanScreenState();
}

class _EditPlanScreenState extends State<EditPlanScreen> {
  final TextEditingController budgetController = TextEditingController();

  List<Map<String, dynamic>> foodItems = [];
  Map<int, int> selectedQuantities = {};
  DateTime? selectedDate;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadPlan();
  }

  Future<void> loadPlan() async {
    final availableItems = await DatabaseHelper.instance.getFoodItems();
    final savedItems = await DatabaseHelper.instance.getOrderPlanItems(
      widget.plan['id'],
    );

    final quantities = <int, int>{};

    for (final savedItem in savedItems) {
      final matchingItem = availableItems.firstWhere(
            (item) => item['name'] == savedItem['name'],
        orElse: () => {},
      );

      if (matchingItem.isNotEmpty) {
        quantities[matchingItem['id'] as int] =
        savedItem['quantity'] as int;
      }
    }

    if (!mounted) return;

    setState(() {
      foodItems = availableItems;
      selectedQuantities = quantities;
      selectedDate = DateTime.parse(widget.plan['order_date']);
      budgetController.text =
          (widget.plan['target_budget'] / 100).toStringAsFixed(2);
      isLoading = false;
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

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  void changeQuantity(int itemId, int change) {
    setState(() {
      final currentQuantity = selectedQuantities[itemId] ?? 0;
      final newQuantity = currentQuantity + change;

      if (newQuantity <= 0) {
        selectedQuantities.remove(itemId);
      } else {
        selectedQuantities[itemId] = newQuantity;
      }
    });
  }

  Future<void> saveChanges() async {
    final budget = double.tryParse(budgetController.text);

    if (budget == null || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid budget')),
      );
      return;
    }

    if (selectedQuantities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one food item')),
      );
      return;
    }

    if (totalCost > budgetInCents) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your total exceeds your budget')),
      );
      return;
    }

    if (selectedDate == null) return;

    final formattedDate =
        '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}';

    await DatabaseHelper.instance.updateOrderPlan(
      planId: widget.plan['id'],
      orderDate: formattedDate,
      targetBudget: budgetInCents,
      totalCost: totalCost,
      selectedQuantities: selectedQuantities,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Food plan updated successfully')),
    );

    Navigator.pop(context, true);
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
        title: const Text('Edit Food Plan'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: budgetController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Daily Budget',
                    prefixText: '\$',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: chooseDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      selectedDate == null
                          ? 'Choose Date'
                          : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select Food Items',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: foodItems.length,
              itemBuilder: (context, index) {
                final item = foodItems[index];
                final quantity =
                    selectedQuantities[item['id']] ?? 0;

                return Card(
                  color: const Color(0xFF292929),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(item['name']),
                    subtitle: Text(
                      '${item['category']} • \$${(item['price_cents'] / 100).toStringAsFixed(2)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: quantity > 0
                              ? () => changeQuantity(item['id'], -1)
                              : null,
                          icon: const Icon(
                            Icons.remove_circle_outline,
                          ),
                        ),
                        Text(
                          '$quantity',
                          style: const TextStyle(fontSize: 16),
                        ),
                        IconButton(
                          onPressed: () =>
                              changeQuantity(item['id'], 1),
                          icon: const Icon(
                            Icons.add_circle_outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF292929),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Updated Total'),
                    Text(
                      '\$${(totalCost / 100).toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFFFFB300),
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
