
import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'plan_details_screen.dart';

class SavedPlansScreen extends StatefulWidget {
  const SavedPlansScreen({super.key});

  @override
  State<SavedPlansScreen> createState() => _SavedPlansScreenState();
}

class _SavedPlansScreenState extends State<SavedPlansScreen> {
  List<Map<String, dynamic>> plans = [];

  @override
  void initState() {
    super.initState();
    loadPlans();
  }

  Future<void> loadPlans() async {
    final savedPlans = await DatabaseHelper.instance.getOrderPlans();

    if (!mounted) return;

    setState(() {
      plans = savedPlans;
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
        title: const Text('Saved Food Plans'),
        centerTitle: true,
      ),
      body: plans.isEmpty
          ? const Center(
        child: Text(
          'No saved food plans yet.',
          style: TextStyle(fontSize: 16),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: plans.length,
        itemBuilder: (context, index) {
          final plan = plans[index];

          return Card(
            color: const Color(0xFF292929),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(
                Icons.calendar_month,
                color: Color(0xFFE53935),
              ),
              title: Text(
                formatDate(plan['order_date']),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                'Budget: \$${(plan['target_budget'] / 100).toStringAsFixed(2)}',
              ),
              trailing: Text(
                '\$${(plan['total_cost'] / 100).toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Color(0xFFFFB300),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PlanDetailsScreen(
                      plan: plan,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
