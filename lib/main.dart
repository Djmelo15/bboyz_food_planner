
import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() {
  runApp(const BboyzApp());
}

class BboyzApp extends StatelessWidget {
  const BboyzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BBOYZ Food Planner',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF181818),
        primaryColor: const Color(0xFFE53935),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFFE53935),
          secondary: const Color(0xFFFFB300),
          surface: const Color(0xFF292929),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF181818),
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> foodItems = [];

  Future<void> loadFoodItems() async {
    final items = await DatabaseHelper.instance.getFoodItems();

    if (!mounted) return;

    setState(() {
      foodItems = items;
    });
  }

  @override
  void initState() {
    super.initState();
    loadFoodItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BBOYZ FOOD PLANNER',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: foodItems.isEmpty
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: foodItems.length,
        itemBuilder: (context, index) {
          final item = foodItems[index];

          return Card(
            color: const Color(0xFF292929),
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(
                Icons.fastfood,
                color: Color(0xFFE53935),
              ),
              title: Text(item['name']),
              subtitle: Text(item['category']),
              trailing: Text(
                '\$${(item['price_cents'] / 100).toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Color(0xFFFFB300),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
