import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/alert_model.dart';
import '../models/expense_model.dart';
import '../models/warranty_model.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const String _dbName = 'mint_vault_offline.db';
  static const int _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = join(dbPath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE expenses (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            currency_code TEXT NOT NULL,
            category TEXT NOT NULL,
            payment_method TEXT NOT NULL,
            date TEXT NOT NULL,
            notes TEXT,
            receipt_path TEXT,
            linked_warranty_id TEXT,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE warranties (
            id TEXT PRIMARY KEY,
            product_name TEXT NOT NULL,
            brand_or_store TEXT NOT NULL,
            purchase_price REAL NOT NULL,
            currency_code TEXT NOT NULL,
            coverage_type TEXT NOT NULL,
            duration_months INTEGER NOT NULL,
            purchase_date TEXT NOT NULL,
            expiry_date TEXT NOT NULL,
            serial_number TEXT,
            notes TEXT,
            receipt_path TEXT,
            linked_expense_id TEXT,
            reminder_days TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE alerts (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            subtitle TEXT NOT NULL,
            type TEXT NOT NULL,
            reference_id TEXT,
            is_read INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // --- Expenses ---
  Future<List<ExpenseModel>> getAllExpenses() async {
    final db = await database;
    final rows = await db.query('expenses', orderBy: 'date DESC, created_at DESC');
    return rows.map(ExpenseModel.fromMap).toList();
  }

  Future<void> upsertExpense(ExpenseModel expense) async {
    final db = await database;
    await db.insert(
      'expenses',
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteExpense(String id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // --- Warranties ---
  Future<List<WarrantyModel>> getAllWarranties() async {
    final db = await database;
    final rows = await db.query('warranties', orderBy: 'expiry_date ASC');
    return rows.map(WarrantyModel.fromMap).toList();
  }

  Future<void> upsertWarranty(WarrantyModel warranty) async {
    final db = await database;
    await db.insert(
      'warranties',
      warranty.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteWarranty(String id) async {
    final db = await database;
    await db.delete('warranties', where: 'id = ?', whereArgs: [id]);
  }

  // --- Alerts ---
  Future<List<AlertModel>> getAllAlerts() async {
    final db = await database;
    final rows = await db.query('alerts', orderBy: 'created_at DESC');
    return rows.map(AlertModel.fromMap).toList();
  }

  Future<void> upsertAlert(AlertModel alert) async {
    final db = await database;
    await db.insert(
      'alerts',
      alert.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> markAllAlertsRead() async {
    final db = await database;
    await db.update('alerts', {'is_read': 1});
  }

  Future<void> markAlertRead(String id) async {
    final db = await database;
    await db.update('alerts', {'is_read': 1}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAlert(String id) async {
    final db = await database;
    await db.delete('alerts', where: 'id = ?', whereArgs: [id]);
  }

  // --- Bulk / Reset ---
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('expenses');
      await txn.delete('warranties');
      await txn.delete('alerts');
    });
  }

  Future<void> importBulk({
    required List<ExpenseModel> expenses,
    required List<WarrantyModel> warranties,
    required List<AlertModel> alerts,
    required bool replaceExisting,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      if (replaceExisting) {
        await txn.delete('expenses');
        await txn.delete('warranties');
        await txn.delete('alerts');
      }
      for (final e in expenses) {
        await txn.insert(
          'expenses',
          e.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final w in warranties) {
        await txn.insert(
          'warranties',
          w.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final a in alerts) {
        await txn.insert(
          'alerts',
          a.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}