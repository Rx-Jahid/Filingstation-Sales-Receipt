import 'package:sqflite/sqflite.dart';
import 'package:flingstation2/core/constants/db_constants.dart';
import 'package:flingstation2/core/database/database_helper.dart';
import 'package:flingstation2/features/shifts/data/models/shift_model.dart';

class ShiftClosingRecord {
  final int? id;
  final String date;
  final String closedAtIso;
  final String shiftId;
  final String shiftName;
  final String cashierName;
  final double totalRevenue;
  final int receiptCount;

  const ShiftClosingRecord({
    this.id,
    required this.date,
    required this.closedAtIso,
    required this.shiftId,
    required this.shiftName,
    required this.cashierName,
    required this.totalRevenue,
    required this.receiptCount,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      DbConstants.colClosingDate: date,
      DbConstants.colClosingDateIso: closedAtIso,
      DbConstants.colClosingShiftId: shiftId,
      DbConstants.colClosingShiftName: shiftName,
      DbConstants.colClosingCashierName: cashierName,
      DbConstants.colClosingTotalRevenue: totalRevenue,
      DbConstants.colClosingReceiptCount: receiptCount,
    };
    if (id != null) map[DbConstants.colClosingId] = id;
    return map;
  }

  factory ShiftClosingRecord.fromMap(Map<String, dynamic> map) {
    return ShiftClosingRecord(
      id: map[DbConstants.colClosingId] as int?,
      date: (map[DbConstants.colClosingDate] ?? '').toString(),
      closedAtIso: (map[DbConstants.colClosingDateIso] ?? '').toString(),
      shiftId: (map[DbConstants.colClosingShiftId] ?? '').toString(),
      shiftName: (map[DbConstants.colClosingShiftName] ?? '').toString(),
      cashierName: (map[DbConstants.colClosingCashierName] ?? '').toString(),
      totalRevenue:
          ((map[DbConstants.colClosingTotalRevenue] ?? 0) as num).toDouble(),
      receiptCount: (map[DbConstants.colClosingReceiptCount] ?? 0) as int,
    );
  }
}

class ShiftRepository {
  final DatabaseHelper _dbHelper;

  ShiftRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<List<ShiftModel>> getAllShifts() async {
    final db = await _dbHelper.database;
    final rows = await db.query(DbConstants.tableShifts);
    return rows
        .map(
          (r) => ShiftModel(
            id: (r[DbConstants.colShiftId] ?? '').toString(),
            name: (r[DbConstants.colShiftName] ?? '').toString(),
            startTime: (r[DbConstants.colShiftStart] ?? '').toString(),
            endTime: (r[DbConstants.colShiftEnd] ?? '').toString(),
            cashierName: (r[DbConstants.colShiftCashier] ?? '').toString(),
          ),
        )
        .toList();
  }

  Future<void> upsertShift(ShiftModel shift) async {
    final db = await _dbHelper.database;
    await db.insert(
      DbConstants.tableShifts,
      {
        DbConstants.colShiftId: shift.id,
        DbConstants.colShiftName: shift.name,
        DbConstants.colShiftStart: shift.startTime,
        DbConstants.colShiftEnd: shift.endTime,
        DbConstants.colShiftCashier: shift.cashierName,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> replaceAllShifts(List<ShiftModel> shifts) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete(DbConstants.tableShifts);
      for (final s in shifts) {
        await txn.insert(DbConstants.tableShifts, {
          DbConstants.colShiftId: s.id,
          DbConstants.colShiftName: s.name,
          DbConstants.colShiftStart: s.startTime,
          DbConstants.colShiftEnd: s.endTime,
          DbConstants.colShiftCashier: s.cashierName,
        });
      }
    });
  }

  Future<void> deleteShift(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DbConstants.tableShifts,
      where: '${DbConstants.colShiftId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<String>> getAllCashiers() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbConstants.tableCashiers,
      orderBy: '${DbConstants.colCashierId} ASC',
    );
    return rows.map((r) => (r[DbConstants.colCashierName] ?? '').toString()).toList();
  }

  Future<void> insertCashier(String name) async {
    final db = await _dbHelper.database;
    await db.insert(
      DbConstants.tableCashiers,
      {DbConstants.colCashierName: name},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> deleteCashier(String name) async {
    final db = await _dbHelper.database;
    await db.delete(
      DbConstants.tableCashiers,
      where: '${DbConstants.colCashierName} = ?',
      whereArgs: [name],
    );
  }

  Future<void> insertShiftClosing(ShiftClosingRecord record) async {
    final db = await _dbHelper.database;
    await db.insert(DbConstants.tableShiftClosings, record.toMap());
  }

  Future<List<ShiftClosingRecord>> getShiftClosings() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbConstants.tableShiftClosings,
      orderBy: '${DbConstants.colClosingId} DESC',
    );
    return rows.map(ShiftClosingRecord.fromMap).toList();
  }
}
