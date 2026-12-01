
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
  DateTime? selectedDate;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadPlans();
  }

  Future<void> loadPlans() async {
    setState(() {
      isLoading = true;
    });

    final savedPlans = await DatabaseHelper.instance.getOrderPlans();

    if (!mounted) return;

    setState(() {
      plans = savedPlans;
      isLoading = false;
    });
  }

  Future<void> searchPlansByDate(DateTime date) async {
    final formattedDate =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    setState(() {
      selectedDate = date;
      isLoading = true;
    });

    final matchingPlans =
    await DatabaseHelper.instance.getOrderPlansByDate(formattedDate);

    if (!mounted) return;

    setState(() {
      plans = matchingPlans;
      isLoading = false;
    });
  }

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      await searchPlansByDate(date);
    }
  }

  Future<void> clearSearch() async {
    setState(() {
      selectedDate = null;
    });

    await loadPlans();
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: selectDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      selectedDate == null
                          ? 'Search Plans by Date'
                          : 'Selected: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                    ),
                  ),
                ),
                if (selectedDate != null)
                  TextButton.icon(
                    onPressed: clearSearch,
                    icon: const Icon(Icons.clear),
                    label: const Text('Clear Date Search'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : plans.isEmpty
                ? Center(
              child: Text(
                selectedDate == null
                    ? 'No saved food plans yet.'
                    : 'No food plans found for this date.',
                style: const TextStyle(fontSize: 16),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
          ),
        ],
      ),
    );
  }
}
