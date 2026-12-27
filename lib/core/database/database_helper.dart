import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:flingstation2/core/constants/app_constants.dart';
import 'package:flingstation2/core/constants/db_constants.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, DbConstants.dbName);
    return openDatabase(
      path,
      version: DbConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbConstants.tableExtraItems} (
        ${DbConstants.colExId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.colExName} TEXT NOT NULL,
        ${DbConstants.colExPrice} REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableSales} (
        ${DbConstants.colSaleId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.colSaleDate} TEXT NOT NULL,
        ${DbConstants.colSaleDateIso} TEXT,
        ${DbConstants.colSaleReceipt} TEXT NOT NULL,
        ${DbConstants.colSaleCarNo} TEXT NOT NULL,
        ${DbConstants.colSaleMainItemName} TEXT NOT NULL,
        ${DbConstants.colSaleMainItemRate} REAL NOT NULL,
        ${DbConstants.colSaleGrandTotal} REAL NOT NULL,
        ${DbConstants.colSaleMainItemQty} REAL NOT NULL,
        ${DbConstants.colSaleMainItemTotal} REAL NOT NULL,
        ${DbConstants.colSaleShiftId} TEXT,
        ${DbConstants.colSaleShiftName} TEXT,
        ${DbConstants.colSaleCashierName} TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableSaleExtraItems} (
        ${DbConstants.colSellExId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.colSellExDate} TEXT NOT NULL,
        ${DbConstants.colSellExReceipt} TEXT NOT NULL,
        ${DbConstants.colSellExName} TEXT NOT NULL,
        ${DbConstants.colSellExPrice} REAL NOT NULL,
        ${DbConstants.colSellExTotal} REAL NOT NULL,
        ${DbConstants.colSellExGroup} TEXT
      )
    ''');

    await _createShiftTables(db);
    await _seedDefaultExtraItems(db);
  }

  Future<void> _createShiftTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbConstants.tableShifts} (
        ${DbConstants.colShiftId} TEXT PRIMARY KEY,
        ${DbConstants.colShiftName} TEXT NOT NULL,
        ${DbConstants.colShiftStart} TEXT NOT NULL,
        ${DbConstants.colShiftEnd} TEXT NOT NULL,
        ${DbConstants.colShiftCashier} TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbConstants.tableCashiers} (
        ${DbConstants.colCashierId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.colCashierName} TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbConstants.tableShiftClosings} (
        ${DbConstants.colClosingId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.colClosingDate} TEXT NOT NULL,
        ${DbConstants.colClosingDateIso} TEXT NOT NULL,
        ${DbConstants.colClosingShiftId} TEXT NOT NULL,
        ${DbConstants.colClosingShiftName} TEXT NOT NULL,
        ${DbConstants.colClosingCashierName} TEXT,
        ${DbConstants.colClosingTotalRevenue} REAL NOT NULL,
        ${DbConstants.colClosingReceiptCount} INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Safely add ISO date column for reliable date-based cleanup
      final columns = await db.rawQuery(
        'PRAGMA table_info(${DbConstants.tableSales})',
      );
      final hasIso = columns.any(
        (c) => c['name'] == DbConstants.colSaleDateIso,
      );
      if (!hasIso) {
        await db.execute(
          'ALTER TABLE ${DbConstants.tableSales} '
          'ADD COLUMN ${DbConstants.colSaleDateIso} TEXT',
        );
      }

      // Seed default extra items if table is empty
      final countResult = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM ${DbConstants.tableExtraItems}',
      );
      final count = Sqflite.firstIntValue(countResult) ?? 0;
      if (count == 0) {
        await _seedDefaultExtraItems(db);
      }
    }

    if (oldVersion < 3) {
      final columns = await db.rawQuery(
        'PRAGMA table_info(${DbConstants.tableSales})',
      );
      final colNames = columns.map((c) => c['name']).toSet();
      if (!colNames.contains(DbConstants.colSaleShiftId)) {
        await db.execute(
          'ALTER TABLE ${DbConstants.tableSales} ADD COLUMN ${DbConstants.colSaleShiftId} TEXT',
        );
      }
      if (!colNames.contains(DbConstants.colSaleShiftName)) {
        await db.execute(
          'ALTER TABLE ${DbConstants.tableSales} ADD COLUMN ${DbConstants.colSaleShiftName} TEXT',
        );
      }
      if (!colNames.contains(DbConstants.colSaleCashierName)) {
        await db.execute(
          'ALTER TABLE ${DbConstants.tableSales} ADD COLUMN ${DbConstants.colSaleCashierName} TEXT',
        );
      }
    }

    if (oldVersion < 4) {
      await _createShiftTables(db);
    }
  }

  Future<void> _seedDefaultExtraItems(Database db) async {
    final batch = db.batch();
    for (final item in AppConstants.defaultExtraItems) {
      batch.insert(DbConstants.tableExtraItems, {
        DbConstants.colExName: item['name'],
        DbConstants.colExPrice: item['price'],
      });
    }
    await batch.commit(noResult: true);
  }
}
