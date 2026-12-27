import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_constants.dart';

class StorageService extends GetxService {
  late final GetStorage _box;

  static const String _keyStationName = 'station_name';
  static const String _keyStationAddress = 'station_address';
  static const String _keyStationPhone = 'station_phone';
  static const String _keyPrinterName = 'printer_name';
  static const String _keyPrinterMac = 'printer_mac';
  static const String _keyPaperSizeMm = 'printer_paper_size_mm';
  static const String _keyAutoReconnect = 'printer_auto_reconnect';
  static const String _keyLastReceiptNo = 'last_receipt_no';
  static const String _keyLanguageCode = 'app_language_code';
  static const String _keyReceiptLanguageCode = 'receipt_language_code';
  static const String _keyShiftEnabled = 'shift_enabled';
  static const String _keyShiftsList = 'shifts_list';
  static const String _keyActiveShiftId = 'active_shift_id';
  static const String _keyClosedShiftsDate = 'closed_shifts_date';
  static const String _keyClosedShiftIds = 'closed_shift_ids';
  static const String _keyCashiersList = 'cashiers_list';
  static const String _keyReportFilterIndex = 'report_filter_index';
  static const String _keyReportShiftFilter = 'report_shift_filter';

  Future<StorageService> init() async {
    await GetStorage.init();
    _box = GetStorage();
    _initDefaults();
    return this;
  }

  void _initDefaults() {
    for (final product in AppConstants.mainProducts) {
      if (_box.read(product.key) == null) {
        _box.write(product.key, product.defaultPrice);
      }
    }
    _box.writeIfNull(_keyStationPhone, AppConstants.defaultStationPhone);
    _box.writeIfNull(_keyPaperSizeMm, 80);
    _box.writeIfNull(_keyAutoReconnect, true);
    _box.writeIfNull(_keyLastReceiptNo, 1000);
    _box.writeIfNull(_keyLanguageCode, 'bn');
    _box.writeIfNull(_keyReceiptLanguageCode, 'bn');
    _box.writeIfNull(_keyShiftEnabled, true);
    _box.writeIfNull(_keyReportFilterIndex, 0);
  }

  // Persisted Report Settings
  int get reportFilterIndex => _box.read<int>(_keyReportFilterIndex) ?? 0;

  Future<void> setReportFilterIndex(int index) async {
    await _box.write(_keyReportFilterIndex, index);
  }

  String get reportShiftFilter =>
      _box.read<String>(_keyReportShiftFilter) ?? '';

  Future<void> setReportShiftFilter(String shiftId) async {
    await _box.write(_keyReportShiftFilter, shiftId);
  }

  // Shift storage
  bool get shiftEnabled => _box.read<bool>(_keyShiftEnabled) ?? true;

  Future<void> setShiftEnabled(bool value) async {
    await _box.write(_keyShiftEnabled, value);
  }

  List<Map<String, dynamic>> getSavedShiftsRaw() {
    final raw = _box.read(_keyShiftsList);
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return [];
  }

  Future<void> saveShiftsRaw(List<Map<String, dynamic>> shifts) async {
    await _box.write(_keyShiftsList, shifts);
  }

  String? get activeShiftId => _box.read<String>(_keyActiveShiftId);

  Future<void> setActiveShiftId(String? id) async {
    if (id == null) {
      await _box.remove(_keyActiveShiftId);
    } else {
      await _box.write(_keyActiveShiftId, id);
    }
  }

  List<String> getClosedShiftIdsForDate(String dateStr) {
    final savedDate = _box.read<String>(_keyClosedShiftsDate);
    if (savedDate != dateStr) return [];
    final raw = _box.read(_keyClosedShiftIds);
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    return [];
  }

  Future<void> saveClosedShiftIdsForDate(
    String dateStr,
    List<String> ids,
  ) async {
    await _box.write(_keyClosedShiftsDate, dateStr);
    await _box.write(_keyClosedShiftIds, ids);
  }

  List<String> getSavedCashiers() {
    final raw = _box.read(_keyCashiersList);
    if (raw is List) {
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }
    return [];
  }

  Future<void> saveCashiers(List<String> cashiers) async {
    await _box.write(_keyCashiersList, cashiers);
  }

  // App Language (Bangla default)
  String get languageCode => _box.read<String>(_keyLanguageCode) ?? 'bn';

  Locale get currentLocale =>
      languageCode == 'en' ? const Locale('en', 'US') : const Locale('bn', 'BD');

  Future<void> setLanguageCode(String code) async {
    await _box.write(_keyLanguageCode, code);
    Get.updateLocale(
      code == 'en' ? const Locale('en', 'US') : const Locale('bn', 'BD'),
    );
  }

  // Separate Receipt Language (Bangla default)
  String get receiptLanguageCode =>
      _box.read<String>(_keyReceiptLanguageCode) ?? 'bn';

  Future<void> setReceiptLanguageCode(String code) async {
    await _box.write(_keyReceiptLanguageCode, code);
  }

  // Main product prices
  double getMainProductPrice(String key) {
    final val = _box.read(key);
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? 0.0;
    final fallback = AppConstants.findMainProduct(key)?.defaultPrice ?? 0.0;
    return fallback;
  }

  Future<void> setMainProductPrice(String key, double price) async {
    await _box.write(key, price);
  }

  // Station info (falls back to localized default unless customized)
  String get stationName {
    final custom = _box.read<String>(_keyStationName);
    if (custom != null &&
        custom.trim().isNotEmpty &&
        custom != AppConstants.defaultStationName) {
      return custom;
    }
    return 'station_default_name'.tr;
  }

  String get stationAddress {
    final custom = _box.read<String>(_keyStationAddress);
    if (custom != null &&
        custom.trim().isNotEmpty &&
        custom != AppConstants.defaultStationAddress) {
      return custom;
    }
    return 'station_default_address'.tr;
  }

  String? get customStationName => _box.read<String>(_keyStationName);
  String? get customStationAddress => _box.read<String>(_keyStationAddress);
  String get stationPhone =>
      _box.read<String>(_keyStationPhone) ?? AppConstants.defaultStationPhone;

  Future<void> saveStationInfo({
    required String name,
    required String address,
    required String phone,
  }) async {
    await _box.write(_keyStationName, name.trim());
    await _box.write(_keyStationAddress, address.trim());
    await _box.write(_keyStationPhone, phone.trim());
  }

  // Printer config
  String? get savedPrinterName => _box.read<String>(_keyPrinterName);
  String? get savedPrinterMac => _box.read<String>(_keyPrinterMac);
  int get paperSizeMm => _box.read<int>(_keyPaperSizeMm) ?? 80;
  bool get autoReconnect => _box.read<bool>(_keyAutoReconnect) ?? true;

  Future<void> savePrinter({
    required String name,
    required String mac,
  }) async {
    await _box.write(_keyPrinterName, name);
    await _box.write(_keyPrinterMac, mac);
  }

  Future<void> clearSavedPrinter() async {
    await _box.remove(_keyPrinterName);
    await _box.remove(_keyPrinterMac);
  }

  Future<void> setPaperSizeMm(int mm) async {
    await _box.write(_keyPaperSizeMm, mm);
  }

  Future<void> setAutoReconnect(bool value) async {
    await _box.write(_keyAutoReconnect, value);
  }

  // Receipt counter
  int getNextReceiptNumber() {
    final current = _box.read<int>(_keyLastReceiptNo) ?? 1000;
    final next = current + 1;
    _box.write(_keyLastReceiptNo, next);
    return next;
  }
}
