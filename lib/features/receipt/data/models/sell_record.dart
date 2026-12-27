import 'package:flingstation2/core/constants/db_constants.dart';

class SellRecord {
  final int? id;
  final String date;
  final String? dateIso;
  final String receiptNo;
  final String carNo;
  final String mainItemName;
  final double mainItemRate;
  final double mainItemQuantity;
  final double mainItemTotalPrice;
  final double grandTotal;
  final String? shiftId;
  final String? shiftName;
  final String? cashierName;

  const SellRecord({
    this.id,
    required this.date,
    this.dateIso,
    required this.receiptNo,
    required this.carNo,
    required this.mainItemName,
    required this.mainItemRate,
    required this.mainItemQuantity,
    required this.mainItemTotalPrice,
    required this.grandTotal,
    this.shiftId,
    this.shiftName,
    this.cashierName,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      DbConstants.colSaleDate: date,
      DbConstants.colSaleDateIso: dateIso,
      DbConstants.colSaleReceipt: receiptNo,
      DbConstants.colSaleCarNo: carNo,
      DbConstants.colSaleMainItemName: mainItemName,
      DbConstants.colSaleMainItemRate: mainItemRate,
      DbConstants.colSaleMainItemQty: mainItemQuantity,
      DbConstants.colSaleMainItemTotal: mainItemTotalPrice,
      DbConstants.colSaleGrandTotal: grandTotal,
      DbConstants.colSaleShiftId: shiftId,
      DbConstants.colSaleShiftName: shiftName,
      DbConstants.colSaleCashierName: cashierName,
    };
    if (id != null) {
      map[DbConstants.colSaleId] = id;
    }
    return map;
  }

  factory SellRecord.fromMap(Map<String, dynamic> map) {
    return SellRecord(
      id: map[DbConstants.colSaleId] as int?,
      date: (map[DbConstants.colSaleDate] ?? '').toString(),
      dateIso: map[DbConstants.colSaleDateIso]?.toString(),
      receiptNo: (map[DbConstants.colSaleReceipt] ?? '').toString(),
      carNo: (map[DbConstants.colSaleCarNo] ?? '').toString(),
      mainItemName: (map[DbConstants.colSaleMainItemName] ?? '').toString(),
      mainItemRate:
          ((map[DbConstants.colSaleMainItemRate] ?? 0) as num).toDouble(),
      mainItemQuantity:
          ((map[DbConstants.colSaleMainItemQty] ?? 0) as num).toDouble(),
      mainItemTotalPrice:
          ((map[DbConstants.colSaleMainItemTotal] ?? 0) as num).toDouble(),
      grandTotal:
          ((map[DbConstants.colSaleGrandTotal] ?? 0) as num).toDouble(),
      shiftId: map[DbConstants.colSaleShiftId]?.toString(),
      shiftName: map[DbConstants.colSaleShiftName]?.toString(),
      cashierName: map[DbConstants.colSaleCashierName]?.toString(),
    );
  }
}
