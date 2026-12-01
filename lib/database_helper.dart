
import 'menu_data.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('bboyz.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        price_cents INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_date TEXT NOT NULL,
        target_budget INTEGER NOT NULL,
        total_cost INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_plan_id INTEGER NOT NULL,
        food_item_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (order_plan_id) REFERENCES order_plans (id),
        FOREIGN KEY (food_item_id) REFERENCES food_items (id)
      )
    ''');

    for (final item in menuItems) {
      await db.insert('food_items', item);
    }
  }

  Future<List<Map<String, dynamic>>> getFoodItems() async {
    final db = await instance.database;
    return await db.query('food_items', orderBy: 'category, name');
  }

  Future<int> insertFoodItem({
    required String name,
    required String category,
    required int priceCents,
  }) async {
    final db = await instance.database;

    return await db.insert('food_items', {
      'name': name,
      'category': category,
      'price_cents': priceCents,
    });
  }


  Future<int> updateFoodItem({
    required int id,
    required String name,
    required String category,
    required int priceCents,
  }) async {
    final db = await instance.database;

    return await db.update(
      'food_items',
      {
        'name': name,
        'category': category,
        'price_cents': priceCents,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteFoodItem(int id) async {
    final db = await instance.database;

    final existingPlans = await db.query(
      'order_plan_items',
      where: 'food_item_id = ?',
      whereArgs: [id],
    );

    if (existingPlans.isNotEmpty) {
      return -1;
    }

    return await db.delete(
      'food_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getOrderPlans() async {
    final db = await instance.database;

    return await db.query(
      'order_plans',
      orderBy: 'order_date DESC, id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getOrderPlansByDate(String date) async {
    final db = await instance.database;

    return await db.query(
      'order_plans',
      where: 'order_date = ?',
      whereArgs: [date],
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getOrderPlanItems(int planId) async {
    final db = await instance.database;

    return await db.rawQuery('''
      SELECT
        food_items.name,
        food_items.category,
        food_items.price_cents,
        order_plan_items.quantity
      FROM order_plan_items
      INNER JOIN food_items
        ON order_plan_items.food_item_id = food_items.id
      WHERE order_plan_items.order_plan_id = ?
      ORDER BY food_items.category, food_items.name
    ''', [planId]);
  }

  Future<int> saveOrderPlan({
    required String orderDate,
    required int targetBudget,
    required int totalCost,
    required Map<int, int> selectedQuantities,
  }) async {
    final db = await instance.database;

    return await db.transaction((txn) async {
      final planId = await txn.insert('order_plans', {
        'order_date': orderDate,
        'target_budget': targetBudget,
        'total_cost': totalCost,
      });

      for (final entry in selectedQuantities.entries) {
        if (entry.value > 0) {
          await txn.insert('order_plan_items', {
            'order_plan_id': planId,
            'food_item_id': entry.key,
            'quantity': entry.value,
          });
        }
      }

      return planId;
    });
  }

  Future<void> updateOrderPlan({
    required int planId,
    required String orderDate,
    required int targetBudget,
    required int totalCost,
    required Map<int, int> selectedQuantities,
  }) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      await txn.update(
        'order_plans',
        {
          'order_date': orderDate,
          'target_budget': targetBudget,
          'total_cost': totalCost,
        },
        where: 'id = ?',
        whereArgs: [planId],
      );

      await txn.delete(
        'order_plan_items',
        where: 'order_plan_id = ?',
        whereArgs: [planId],
      );

      for (final entry in selectedQuantities.entries) {
        if (entry.value > 0) {
          await txn.insert('order_plan_items', {
            'order_plan_id': planId,
            'food_item_id': entry.key,
            'quantity': entry.value,
          });
        }
      }
    });
  }

  Future<void> deleteOrderPlan(int planId) async {
    final db = await instance.database;

    await db.transaction((txn) async {
      await txn.delete(
        'order_plan_items',
        where: 'order_plan_id = ?',
        whereArgs: [planId],
      );

      await txn.delete(
        'order_plans',
        where: 'id = ?',
        whereArgs: [planId],
      );
    });
  }
}
