import 'package:flingstation2/core/constants/db_constants.dart';
import 'package:flingstation2/core/database/database_helper.dart';
import 'package:flingstation2/features/products/data/models/extra_item.dart';

class ExtraItemRepository {
  final DatabaseHelper _dbHelper;

  ExtraItemRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<List<ExtraItem>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbConstants.tableExtraItems,
      orderBy: '${DbConstants.colExId} DESC',
    );
    return rows.map(ExtraItem.fromMap).toList();
  }

  Future<int> insert(ExtraItem item) async {
    final db = await _dbHelper.database;
    return db.insert(DbConstants.tableExtraItems, item.toMap());
  }

  Future<int> update(ExtraItem item) async {
    if (item.exid == null) return 0;
    final db = await _dbHelper.database;
    return db.update(
      DbConstants.tableExtraItems,
      item.toMap(),
      where: '${DbConstants.colExId} = ?',
      whereArgs: [item.exid],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DbConstants.tableExtraItems,
      where: '${DbConstants.colExId} = ?',
      whereArgs: [id],
    );
  }
}
