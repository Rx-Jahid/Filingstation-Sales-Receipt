import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_constants.dart';
import 'package:flingstation2/core/localization/receipt_localizer.dart';
import 'package:flingstation2/core/storage/storage_service.dart';
import 'package:flingstation2/core/utils/app_snackbar.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/features/printer/presentation/controllers/printer_controller.dart';
import 'package:flingstation2/features/products/data/models/extra_item.dart';
import 'package:flingstation2/features/products/presentation/controllers/extra_item_controller.dart';
import 'package:flingstation2/features/products/presentation/controllers/main_product_controller.dart';
import 'package:flingstation2/features/receipt/data/models/extra_sell_record.dart';
import 'package:flingstation2/features/receipt/data/models/sell_record.dart';
import 'package:flingstation2/features/receipt/data/repositories/sell_repository.dart';
import 'package:flingstation2/features/receipt/data/services/receipt_export_service.dart';
import 'package:flingstation2/features/sales_history/presentation/controllers/sales_history_controller.dart';
import 'package:flingstation2/features/shifts/presentation/controllers/shift_controller.dart';

class SelectedExtraItemLine {
  final ExtraItem? item;
  final int quantity;

  const SelectedExtraItemLine({
    this.item,
    this.quantity = 1,
  });

  double get subtotal => (item?.price ?? 0.0) * quantity;

  SelectedExtraItemLine copyWith({
    ExtraItem? item,
    int? quantity,
  }) {
    return SelectedExtraItemLine(
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
    );
  }
}

class ReceiptController extends GetxController {
  final SellRepository _sellRepository = SellRepository();
  final StorageService _storage = Get.find<StorageService>();
  final MainProductController _mainProductController =
      Get.find<MainProductController>();
  final ExtraItemController _extraItemController =
      Get.find<ExtraItemController>();
  final PrinterController _printerController = Get.find<PrinterController>();
  final SalesHistoryController _salesHistoryController =
      Get.find<SalesHistoryController>();
  final ShiftController _shiftController = Get.find<ShiftController>();

  final TextEditingController carNoController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController mainPriceController = TextEditingController();
  final TextEditingController customRateController = TextEditingController();

  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final RxString receiptNo = ''.obs;
  final RxBool useCustomRate = false.obs;
  final RxDouble customRate = 0.0.obs;
  final RxList<SelectedExtraItemLine> selectedExtraLines =
      <SelectedExtraItemLine>[].obs;
  final RxDouble extraTotal = 0.0.obs;
  final RxDouble grandTotal = 0.0.obs;
  final RxBool isSubmitting = false.obs;

  late String productKey;
  SellRecord? existingSale;

  bool get isOthersOnly => productKey == AppConstants.othersKey;
  bool get isViewOnly => existingSale != null;

  double get currentUnitRate {
    if (isOthersOnly) return 0.0;
    if (existingSale != null) return existingSale!.mainItemRate;
    if (useCustomRate.value) return customRate.value;
    return _mainProductController.getPrice(productKey);
  }

  String get displayProductLabel {
    if (isOthersOnly) return 'product_others'.tr;
    return AppConstants.findMainProduct(productKey)?.label ??
        productKey.toUpperCase();
  }

  String get printerProductLabel {
    if (isOthersOnly) return 'OTHERS';
    return AppConstants.findMainProduct(productKey)?.fallbackLabel ??
        productKey.toUpperCase();
  }

  void initForReceipt({
    required String key,
    SellRecord? sale,
  }) {
    productKey = key;
    existingSale = sale;
    selectedExtraLines.clear();
    extraTotal.value = 0.0;
    grandTotal.value = 0.0;

    if (sale != null) {
      receiptNo.value = sale.receiptNo;
      carNoController.text = sale.carNo;
      quantityController.text =
          sale.mainItemQuantity > 0 ? sale.mainItemQuantity.toStringAsFixed(2) : '';
      mainPriceController.text = sale.mainItemTotalPrice > 0
          ? sale.mainItemTotalPrice.toStringAsFixed(2)
          : '';
      grandTotal.value = sale.grandTotal;
      _loadExistingExtraItems(sale.receiptNo);
    } else {
      receiptNo.value = _storage.getNextReceiptNumber().toString();
      selectedDate.value = DateTime.now();
      useCustomRate.value = false;
      final savedRate = _mainProductController.getPrice(key);
      customRate.value = savedRate;
      customRateController.text = savedRate.toStringAsFixed(2);
      carNoController.clear();
      quantityController.clear();
      mainPriceController.clear();
    }
  }

  void toggleCustomRate(bool enabled) {
    useCustomRate.value = enabled;
    if (enabled) {
      final current = customRate.value > 0
          ? customRate.value
          : _mainProductController.getPrice(productKey);
      customRate.value = current;
      customRateController.text = current.toStringAsFixed(2);
    }
    _recalculateMainFromQuantity();
  }

  void onCustomRateChanged(String value) {
    customRate.value = double.tryParse(value.trim()) ?? 0.0;
    _recalculateMainFromQuantity();
  }

  Future<void> updateSavedProductRate(double newRate) async {
    await _mainProductController.updatePrice(productKey, newRate);
    if (!useCustomRate.value) {
      _recalculateMainFromQuantity();
    }
  }

  void _recalculateMainFromQuantity() {
    final qty = double.tryParse(quantityController.text.trim()) ?? 0.0;
    if (qty > 0) {
      final price = qty * currentUnitRate;
      mainPriceController.text = price.toStringAsFixed(2);
    }
    _recalculateTotals();
  }

  Future<void> _loadExistingExtraItems(String recNo) async {
    final extras = await _sellRepository.getExtraItemsForReceipt(recNo);
    selectedExtraLines.assignAll(
      extras.map(
        (e) => SelectedExtraItemLine(
          item: ExtraItem(name: e.itemName, price: e.itemPrice),
          quantity: e.itemPrice > 0
              ? (e.itemTotal / e.itemPrice).round().clamp(1, 999)
              : 1,
        ),
      ),
    );
    _recalculateTotals();
  }

  void onQuantityChanged(String value) {
    final qty = double.tryParse(value.trim()) ?? 0.0;
    final rate = currentUnitRate;
    final price = qty * rate;
    mainPriceController.text = qty > 0 ? price.toStringAsFixed(2) : '';
    _recalculateTotals();
  }

  void onMainPriceChanged(String value) {
    final price = double.tryParse(value.trim()) ?? 0.0;
    final rate = currentUnitRate;
    if (rate > 0 && price > 0) {
      final qty = price / rate;
      quantityController.text = qty.toStringAsFixed(2);
    } else {
      quantityController.text = '';
    }
    _recalculateTotals();
  }

  int addExtraItemLine() {
    if (_extraItemController.extraItems.isEmpty) {
      AppSnackbar.show(
        title: 'no_extra_items_title'.tr,
        message: 'no_extra_items_msg'.tr,
      );
      return -1;
    }
    selectedExtraLines.add(const SelectedExtraItemLine());
    _recalculateTotals();
    return selectedExtraLines.length - 1;
  }

  void updateExtraItemAt(int index, ExtraItem newItem) {
    if (index < 0 || index >= selectedExtraLines.length) return;
    selectedExtraLines[index] =
        selectedExtraLines[index].copyWith(item: newItem);
    _recalculateTotals();
  }

  void updateExtraQuantityAt(int index, int delta) {
    if (index < 0 || index >= selectedExtraLines.length) return;
    final nextQty = selectedExtraLines[index].quantity + delta;
    if (nextQty <= 0) {
      removeExtraItemAt(index);
      return;
    }
    selectedExtraLines[index] =
        selectedExtraLines[index].copyWith(quantity: nextQty);
    _recalculateTotals();
  }

  void removeExtraItemAt(int index) {
    if (index < 0 || index >= selectedExtraLines.length) return;
    selectedExtraLines.removeAt(index);
    _recalculateTotals();
  }

  void _recalculateTotals() {
    final exSum = selectedExtraLines.fold<double>(
      0.0,
      (sum, line) => sum + line.subtotal,
    );
    extraTotal.value = exSum;

    final mainPrice = double.tryParse(mainPriceController.text.trim()) ?? 0.0;
    grandTotal.value = mainPrice + exSum;
  }

  ReceiptExportData buildExportData() {
    final dateStr =
        existingSale?.date ?? Formatters.formatDisplayDate(selectedDate.value);
    final qty = double.tryParse(quantityController.text.trim()) ?? 0.0;
    final mainTotal = double.tryParse(mainPriceController.text.trim()) ?? 0.0;
    final carNo = carNoController.text.trim().isEmpty
        ? 'N/A'
        : carNoController.text.trim();
    final receiptLang = _storage.receiptLanguageCode;
    final stationName = _storage.customStationName?.trim().isNotEmpty == true
        ? _storage.customStationName!.trim()
        : ReceiptLocalizer.tr('station_name', receiptLang);
    final stationAddress =
        _storage.customStationAddress?.trim().isNotEmpty == true
            ? _storage.customStationAddress!.trim()
            : ReceiptLocalizer.tr('station_address', receiptLang);

    return ReceiptExportData(
      stationName: stationName,
      stationAddress: stationAddress,
      stationPhone: _storage.stationPhone,
      date: dateStr,
      receiptNo: receiptNo.value,
      carNo: carNo,
      productKey: productKey,
      mainItemLabel: printerProductLabel,
      mainItemQty: qty,
      mainItemRate: currentUnitRate,
      mainItemTotal: mainTotal,
      hasMainItem: !isOthersOnly && mainTotal > 0,
      extraLines: selectedExtraLines
          .where((line) => line.item != null)
          .map(
            (line) => ReceiptExtraLine(
              name: line.item!.name,
              quantity: line.quantity,
              unitPrice: line.item!.price,
            ),
          )
          .toList(),
      grandTotal: grandTotal.value,
      paperSizeMm: _printerController.paperSizeMm.value,
      receiptLanguage: receiptLang,
    );
  }

  Future<bool> printCurrentReceipt() {
    final data = buildExportData();
    return _printerController.printReceipt(
      date: data.date,
      receiptNo: data.receiptNo,
      carNo: data.carNo,
      mainItemLabel: data.mainItemLabel,
      mainItemQty: data.mainItemQty,
      mainItemRate: data.mainItemRate,
      mainItemTotal: data.mainItemTotal,
      extraLines: data.extraLines,
      grandTotal: data.grandTotal,
      hasMainItem: data.hasMainItem,
    );
  }

  Future<bool> saveAndPrint({required bool saveToDb}) async {
    if (isSubmitting.value) return false;
    isSubmitting.value = true;
    try {
      final dateStr = existingSale?.date ??
          Formatters.formatDisplayDate(selectedDate.value);
      final dateIso = existingSale?.dateIso ??
          Formatters.formatIsoDate(selectedDate.value);
      final carNo = carNoController.text.trim();
      final qty = double.tryParse(quantityController.text.trim()) ?? 0.0;
      final mainTotal =
          double.tryParse(mainPriceController.text.trim()) ?? 0.0;
      final rate = currentUnitRate;

      if (saveToDb) {
        final activeShift = _shiftController.activeShift;
        final saleRecord = SellRecord(
          date: dateStr,
          dateIso: dateIso,
          receiptNo: receiptNo.value,
          carNo: carNo,
          mainItemName: productKey,
          mainItemRate: rate,
          mainItemQuantity: qty,
          mainItemTotalPrice: mainTotal,
          grandTotal: grandTotal.value,
          shiftId: activeShift?.id,
          shiftName: activeShift?.name,
          cashierName: activeShift?.cashierName,
        );

        final extraRecords = selectedExtraLines
            .where((line) => line.item != null)
            .map(
              (line) => ExtraSellRecord(
                date: dateStr,
                receiptNo: receiptNo.value,
                itemName: line.item!.name,
                itemPrice: line.item!.price,
                itemTotal: line.subtotal,
              ),
            )
            .toList();

        await _sellRepository.insertSale(saleRecord, extraRecords);
        await _salesHistoryController.loadSales();
      }

      return await printCurrentReceipt();
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    carNoController.dispose();
    quantityController.dispose();
    mainPriceController.dispose();
    customRateController.dispose();
    super.onClose();
  }
}
