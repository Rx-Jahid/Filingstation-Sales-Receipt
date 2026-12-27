import 'package:get/get.dart';
import 'package:flingstation2/core/storage/storage_service.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/features/receipt/data/models/extra_sell_record.dart';
import 'package:flingstation2/features/receipt/data/models/sell_record.dart';
import 'package:flingstation2/features/receipt/data/repositories/sell_repository.dart';

enum SalesReportFilter { today, month, all }

class SalesHistoryController extends GetxController {
  final SellRepository _repository = SellRepository();
  final StorageService _storage = Get.find<StorageService>();

  final RxList<SellRecord> sales = <SellRecord>[].obs;
  final RxString searchQuery = ''.obs;
  final Rx<SalesReportFilter> reportFilter = SalesReportFilter.today.obs;
  final Rx<DateTime> selectedReportDate = DateTime.now().obs;
  final RxString selectedShiftIdFilter = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    final savedFilterIdx = _storage.reportFilterIndex;
    if (savedFilterIdx >= 0 && savedFilterIdx < SalesReportFilter.values.length) {
      reportFilter.value = SalesReportFilter.values[savedFilterIdx];
    }
    selectedShiftIdFilter.value = _storage.reportShiftFilter;
    loadSales();
  }

  Future<void> setReportFilter(SalesReportFilter filter) async {
    reportFilter.value = filter;
    await _storage.setReportFilterIndex(filter.index);
  }

  Future<void> setShiftFilter(String shiftId) async {
    selectedShiftIdFilter.value = shiftId;
    await _storage.setReportShiftFilter(shiftId);
  }

  Future<void> loadSales() async {
    isLoading.value = true;
    try {
      final list = await _repository.getAllSales();
      sales.assignAll(list);
    } finally {
      isLoading.value = false;
    }
  }

  List<SellRecord> get todaySales {
    final todayStr = Formatters.formatDisplayDate(DateTime.now());
    return sales.where((s) => s.date == todayStr).toList();
  }

  double get todayRevenue =>
      todaySales.fold(0.0, (sum, s) => sum + s.grandTotal);

  int get todayCount => todaySales.length;

  double todayShiftRevenue(String shiftId) {
    return todaySales
        .where((s) => s.shiftId == shiftId)
        .fold(0.0, (sum, s) => sum + s.grandTotal);
  }

  int todayShiftCount(String shiftId) {
    return todaySales.where((s) => s.shiftId == shiftId).length;
  }

  List<SellRecord> get reportSales {
    final targetDate = selectedReportDate.value;
    List<SellRecord> dateFiltered;
    switch (reportFilter.value) {
      case SalesReportFilter.today:
        final dateStr = Formatters.formatDisplayDate(targetDate);
        dateFiltered = sales.where((s) => s.date == dateStr).toList();
      case SalesReportFilter.month:
        final monthSuffix =
            '/${targetDate.month.toString().padLeft(2, '0')}/${targetDate.year}';
        dateFiltered = sales.where((s) => s.date.endsWith(monthSuffix)).toList();
      case SalesReportFilter.all:
        dateFiltered = sales;
    }
    final shiftId = selectedShiftIdFilter.value;
    if (shiftId.isEmpty) return dateFiltered;
    return dateFiltered.where((s) => s.shiftId == shiftId).toList();
  }

  Map<String, double> get shiftBreakdown {
    final map = <String, double>{};
    for (final s in reportSales) {
      final name = (s.shiftName != null && s.shiftName!.isNotEmpty)
          ? s.shiftName!
          : '—';
      map[name] = (map[name] ?? 0.0) + s.grandTotal;
    }
    return map;
  }

  double get reportTotalRevenue =>
      reportSales.fold(0.0, (sum, s) => sum + s.grandTotal);

  double get reportTotalFuelLiters =>
      reportSales.fold(0.0, (sum, s) => sum + s.mainItemQuantity);

  Map<String, double> get productBreakdown {
    final map = <String, double>{};
    for (final s in reportSales) {
      map[s.mainItemName] = (map[s.mainItemName] ?? 0.0) + s.grandTotal;
    }
    return map;
  }

  List<SellRecord> get filteredSales {
    final q = searchQuery.value.trim().toLowerCase();
    final base = reportSales;
    if (q.isEmpty) return base;
    return base.where((s) {
      return s.carNo.toLowerCase().contains(q) ||
          s.receiptNo.toLowerCase().contains(q) ||
          s.mainItemName.toLowerCase().contains(q) ||
          s.date.toLowerCase().contains(q);
    }).toList();
  }

  Future<List<ExtraSellRecord>> getExtraItemsForSale(String receiptNo) {
    return _repository.getExtraItemsForReceipt(receiptNo);
  }

  Future<void> deleteSale(SellRecord sale) async {
    if (sale.id == null) return;
    await _repository.deleteSale(sale.id!, sale.receiptNo);
    await loadSales();
  }

  Future<int> deleteOldSales({int days = 30}) async {
    final count = await _repository.deleteOldSales(olderThanDays: days);
    await loadSales();
    return count;
  }
}
