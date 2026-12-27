import 'package:flingstation2/core/constants/db_constants.dart';

class ExtraSellRecord {
  final int? sellexid;
  final String date;
  final String receiptNo;
  final String itemName;
  final double itemPrice;
  final double itemTotal;
  final String group;

  const ExtraSellRecord({
    this.sellexid,
    required this.date,
    required this.receiptNo,
    required this.itemName,
    required this.itemPrice,
    required this.itemTotal,
    this.group = 'extra',
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      DbConstants.colSellExDate: date,
      DbConstants.colSellExReceipt: receiptNo,
      DbConstants.colSellExName: itemName,
      DbConstants.colSellExPrice: itemPrice,
      DbConstants.colSellExTotal: itemTotal,
      DbConstants.colSellExGroup: group,
    };
    if (sellexid != null) {
      map[DbConstants.colSellExId] = sellexid;
    }
    return map;
  }

  factory ExtraSellRecord.fromMap(Map<String, dynamic> map) {
    return ExtraSellRecord(
      sellexid: map[DbConstants.colSellExId] as int?,
      date: (map[DbConstants.colSellExDate] ?? '').toString(),
      receiptNo: (map[DbConstants.colSellExReceipt] ?? '').toString(),
      itemName: (map[DbConstants.colSellExName] ?? '').toString(),
      itemPrice: ((map[DbConstants.colSellExPrice] ?? 0) as num).toDouble(),
      itemTotal: ((map[DbConstants.colSellExTotal] ?? 0) as num).toDouble(),
      group: (map[DbConstants.colSellExGroup] ?? 'extra').toString(),
    );
  }
}
