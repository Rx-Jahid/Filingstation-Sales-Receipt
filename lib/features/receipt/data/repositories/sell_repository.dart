import 'package:flingstation2/core/constants/db_constants.dart';
import 'package:flingstation2/core/database/database_helper.dart';
import 'package:flingstation2/features/receipt/data/models/extra_sell_record.dart';
import 'package:flingstation2/features/receipt/data/models/sell_record.dart';

class SellRepository {
  final DatabaseHelper _dbHelper;

  SellRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<int> insertSale(
    SellRecord sale,
    List<ExtraSellRecord> extraItems,
  ) async {
    final db = await _dbHelper.database;
    return db.transaction((txn) async {
      final saleId = await txn.insert(DbConstants.tableSales, sale.toMap());
      for (final extra in extraItems) {
        await txn.insert(DbConstants.tableSaleExtraItems, extra.toMap());
      }
      return saleId;
    });
  }

  Future<List<SellRecord>> getAllSales() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbConstants.tableSales,
      orderBy: '${DbConstants.colSaleId} DESC',
    );
    return rows.map(SellRecord.fromMap).toList();
  }

  Future<List<ExtraSellRecord>> getExtraItemsForReceipt(String receiptNo) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbConstants.tableSaleExtraItems,
      where: '${DbConstants.colSellExReceipt} = ?',
      whereArgs: [receiptNo],
      orderBy: '${DbConstants.colSellExId} ASC',
    );
    return rows.map(ExtraSellRecord.fromMap).toList();
  }

  Future<int> deleteOldSales({int olderThanDays = 30}) async {
    final db = await _dbHelper.database;
    final cutoff =
        DateTime.now().subtract(Duration(days: olderThanDays)).toIso8601String();

    return db.transaction((txn) async {
      final deleted = await txn.delete(
        DbConstants.tableSales,
        where:
            '${DbConstants.colSaleDateIso} IS NOT NULL AND ${DbConstants.colSaleDateIso} < ?',
        whereArgs: [cutoff],
      );
      return deleted;
    });
  }

  Future<void> deleteSale(int id, String receiptNo) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete(
        DbConstants.tableSales,
        where: '${DbConstants.colSaleId} = ?',
        whereArgs: [id],
      );
      await txn.delete(
        DbConstants.tableSaleExtraItems,
        where: '${DbConstants.colSellExReceipt} = ?',
        whereArgs: [receiptNo],
      );
    });
  }
}
