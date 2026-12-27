class DbConstants {
  DbConstants._();

  static const String dbName = 'flingstation.db';
  static const int dbVersion = 4;

  // Extra items catalog table
  static const String tableExtraItems = 'addextraitemtable';
  static const String colExId = 'exid';
  static const String colExName = 'extraitem';
  static const String colExPrice = 'extraitemprice';

  // Sales table
  static const String tableSales = 'selltable';
  static const String colSaleId = 'id';
  static const String colSaleDate = 'date';
  static const String colSaleDateIso = 'created_at_iso';
  static const String colSaleReceipt = 'receipt';
  static const String colSaleCarNo = 'carno';
  static const String colSaleMainItemName = 'mainitemname';
  static const String colSaleMainItemRate = 'mainitemrate';
  static const String colSaleMainItemQty = 'mainitemquantity';
  static const String colSaleMainItemTotal = 'mainitemtotalprice';
  static const String colSaleGrandTotal = 'grandtotal';
  static const String colSaleShiftId = 'shift_id';
  static const String colSaleShiftName = 'shift_name';
  static const String colSaleCashierName = 'cashier_name';

  // Sale extra items table
  static const String tableSaleExtraItems = 'sellexitemtable';
  static const String colSellExId = 'sellexid';
  static const String colSellExDate = 'sellexdate';
  static const String colSellExReceipt = 'receipt';
  static const String colSellExName = 'sellextraitemname';
  static const String colSellExPrice = 'sellextraitemprice';
  static const String colSellExTotal = 'sellexitempricetotal';
  static const String colSellExGroup = 'sellexgroup';

  // Shifts table
  static const String tableShifts = 'shifts_table';
  static const String colShiftId = 'shift_id';
  static const String colShiftName = 'name';
  static const String colShiftStart = 'start_time';
  static const String colShiftEnd = 'end_time';
  static const String colShiftCashier = 'cashier_name';

  // Cashiers table
  static const String tableCashiers = 'cashiers_table';
  static const String colCashierId = 'id';
  static const String colCashierName = 'name';

  // Shift closings / daily shift reports table
  static const String tableShiftClosings = 'shift_closings_table';
  static const String colClosingId = 'id';
  static const String colClosingDate = 'date';
  static const String colClosingDateIso = 'closed_at_iso';
  static const String colClosingShiftId = 'shift_id';
  static const String colClosingShiftName = 'shift_name';
  static const String colClosingCashierName = 'cashier_name';
  static const String colClosingTotalRevenue = 'total_revenue';
  static const String colClosingReceiptCount = 'receipt_count';
}
