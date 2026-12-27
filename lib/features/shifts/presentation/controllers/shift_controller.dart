import 'package:get/get.dart';
import 'package:flingstation2/core/storage/storage_service.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/features/shifts/data/models/shift_model.dart';
import 'package:flingstation2/features/shifts/data/repositories/shift_repository.dart';

class ShiftController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final ShiftRepository _repository = ShiftRepository();

  final RxBool shiftEnabled = true.obs;
  final RxList<ShiftModel> shifts = <ShiftModel>[].obs;
  final RxList<String> cashiers = <String>[].obs;
  final RxList<ShiftClosingRecord> closings = <ShiftClosingRecord>[].obs;
  final RxString activeShiftId = ''.obs;
  final RxList<String> closedShiftIdsToday = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    shiftEnabled.value = _storage.shiftEnabled;

    // Load cashiers from SQLite (migrating any legacy GetStorage cashiers)
    var dbCashiers = await _repository.getAllCashiers();
    if (dbCashiers.isEmpty) {
      final legacyCashiers = _storage.getSavedCashiers();
      for (final c in legacyCashiers) {
        await _repository.insertCashier(c);
      }
      dbCashiers = await _repository.getAllCashiers();
    }
    cashiers.assignAll(dbCashiers);

    // Load shifts from SQLite (migrating any legacy GetStorage shifts)
    var dbShifts = await _repository.getAllShifts();
    if (dbShifts.isEmpty) {
      final legacyRaw = _storage.getSavedShiftsRaw();
      if (legacyRaw.isNotEmpty) {
        dbShifts = legacyRaw.map(ShiftModel.fromMap).toList();
        await _repository.replaceAllShifts(dbShifts);
      } else if (shiftEnabled.value) {
        dbShifts = _defaultThreeShifts();
        await _repository.replaceAllShifts(dbShifts);
      }
    }
    shifts.assignAll(dbShifts);

    final todayStr = Formatters.formatDisplayDate(DateTime.now());
    closedShiftIdsToday.assignAll(_storage.getClosedShiftIdsForDate(todayStr));
    closings.assignAll(await _repository.getShiftClosings());

    final savedActive = _storage.activeShiftId ?? '';
    if (shifts.any((s) => s.id == savedActive)) {
      activeShiftId.value = savedActive;
    } else if (shifts.isNotEmpty) {
      activeShiftId.value = shifts.first.id;
      await _storage.setActiveShiftId(activeShiftId.value);
    } else {
      activeShiftId.value = '';
    }
  }

  List<ShiftModel> _defaultThreeShifts() {
    final isEn = _storage.languageCode == 'en';
    return [
      ShiftModel(
        id: 'shift_morning',
        name: isEn ? 'Morning Shift' : 'সকাল শিফট',
        startTime: '06:00 AM',
        endTime: '02:00 PM',
        cashierName: '',
      ),
      ShiftModel(
        id: 'shift_evening',
        name: isEn ? 'Evening Shift' : 'বিকাল শিফট',
        startTime: '02:00 PM',
        endTime: '10:00 PM',
        cashierName: '',
      ),
      ShiftModel(
        id: 'shift_night',
        name: isEn ? 'Night Shift' : 'রাত শিফট',
        startTime: '10:00 PM',
        endTime: '06:00 AM',
        cashierName: '',
      ),
    ];
  }

  ShiftModel? get activeShift {
    if (!shiftEnabled.value || shifts.isEmpty) return null;
    for (final s in shifts) {
      if (s.id == activeShiftId.value) return s;
    }
    return shifts.first;
  }

  bool isShiftClosedToday(String shiftId) {
    return closedShiftIdsToday.contains(shiftId);
  }

  Future<void> toggleShiftEnabled(bool enabled) async {
    shiftEnabled.value = enabled;
    await _storage.setShiftEnabled(enabled);

    if (enabled && shifts.isEmpty) {
      await resetToDefaultShifts();
    }
  }

  Future<void> resetToDefaultShifts() async {
    final defaults = _defaultThreeShifts();
    shifts.assignAll(defaults);
    await _repository.replaceAllShifts(defaults);
    await selectActiveShift(defaults.first.id);
    closedShiftIdsToday.clear();
    final todayStr = Formatters.formatDisplayDate(DateTime.now());
    await _storage.saveClosedShiftIdsForDate(todayStr, []);
  }

  Future<void> clearAllShifts() async {
    shifts.clear();
    activeShiftId.value = '';
    closedShiftIdsToday.clear();
    await _repository.replaceAllShifts([]);
    await _storage.setActiveShiftId(null);
    final todayStr = Formatters.formatDisplayDate(DateTime.now());
    await _storage.saveClosedShiftIdsForDate(todayStr, []);
  }

  Future<void> addShift({
    required String name,
    required String startTime,
    required String endTime,
    String cashierName = '',
  }) async {
    final newShift = ShiftModel(
      id: 'shift_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      startTime: startTime.trim(),
      endTime: endTime.trim(),
      cashierName: cashierName.trim(),
    );
    shifts.add(newShift);
    await _repository.upsertShift(newShift);
    if (activeShiftId.value.isEmpty) {
      await selectActiveShift(newShift.id);
    }
  }

  Future<void> updateShift(ShiftModel updated) async {
    final idx = shifts.indexWhere((s) => s.id == updated.id);
    if (idx == -1) return;
    shifts[idx] = updated;
    await _repository.upsertShift(updated);
  }

  Future<void> deleteShift(String id) async {
    shifts.removeWhere((s) => s.id == id);
    closedShiftIdsToday.remove(id);
    await _repository.deleteShift(id);
    if (activeShiftId.value == id) {
      final nextId = shifts.isNotEmpty ? shifts.first.id : '';
      activeShiftId.value = nextId;
      await _storage.setActiveShiftId(nextId.isEmpty ? null : nextId);
    }
  }

  Future<void> selectActiveShift(String id) async {
    activeShiftId.value = id;
    if (closedShiftIdsToday.contains(id)) {
      closedShiftIdsToday.remove(id);
      final todayStr = Formatters.formatDisplayDate(DateTime.now());
      await _storage.saveClosedShiftIdsForDate(todayStr, closedShiftIdsToday);
    }
    await _storage.setActiveShiftId(id);
  }

  Future<ShiftModel?> closeActiveShift({
    double totalRevenue = 0.0,
    int receiptCount = 0,
  }) async {
    final current = activeShift;
    if (current == null) return null;

    final now = DateTime.now();
    final todayStr = Formatters.formatDisplayDate(now);
    await _repository.insertShiftClosing(
      ShiftClosingRecord(
        date: todayStr,
        closedAtIso: now.toIso8601String(),
        shiftId: current.id,
        shiftName: current.name,
        cashierName: current.cashierName,
        totalRevenue: totalRevenue,
        receiptCount: receiptCount,
      ),
    );
    closings.assignAll(await _repository.getShiftClosings());

    if (!closedShiftIdsToday.contains(current.id)) {
      closedShiftIdsToday.add(current.id);
      await _storage.saveClosedShiftIdsForDate(todayStr, closedShiftIdsToday);
    }

    final nextOpen = shifts.firstWhereOrNull(
      (s) => !closedShiftIdsToday.contains(s.id),
    );
    if (nextOpen != null) {
      activeShiftId.value = nextOpen.id;
      await _storage.setActiveShiftId(nextOpen.id);
    }
    return current;
  }

  Future<void> addCashier(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _repository.insertCashier(trimmed);
    cashiers.assignAll(await _repository.getAllCashiers());
  }

  Future<void> deleteCashier(String name) async {
    await _repository.deleteCashier(name);
    cashiers.assignAll(await _repository.getAllCashiers());
  }

  Future<void> assignCashierToShift(String shiftId, String cashierName) async {
    final idx = shifts.indexWhere((s) => s.id == shiftId);
    if (idx == -1) return;
    final updated = shifts[idx].copyWith(cashierName: cashierName.trim());
    shifts[idx] = updated;
    await _repository.upsertShift(updated);
  }
}
