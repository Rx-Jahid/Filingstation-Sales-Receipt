import 'dart:io';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:flingstation2/core/constants/app_constants.dart';
import 'package:flingstation2/core/storage/storage_service.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/features/printer/data/models/bluetooth_printer.dart';

class ReceiptExtraLine {
  final String name;
  final int quantity;
  final double unitPrice;

  const ReceiptExtraLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  double get total => unitPrice * quantity;
}

class PrinterController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  final RxList<BluetoothPrinterDevice> devices = <BluetoothPrinterDevice>[].obs;
  final Rx<BluetoothPrinterDevice?> selectedPrinter =
      Rx<BluetoothPrinterDevice?>(null);
  final RxBool isConnected = false.obs;
  final RxBool isScanning = false.obs;
  final RxBool isConnecting = false.obs;
  final RxString connectingMac = ''.obs;
  final RxString deviceFilter = ''.obs;
  final RxBool bluetoothEnabled = true.obs;
  final RxBool permissionPermanentlyDenied = false.obs;
  final RxInt paperSizeMm = 80.obs;
  final RxBool autoReconnect = true.obs;
  final RxString statusMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    paperSizeMm.value = _storage.paperSizeMm;
    autoReconnect.value = _storage.autoReconnect;

    final savedMac = _storage.savedPrinterMac;
    final savedName = _storage.savedPrinterName;
    if (savedMac != null && savedMac.isNotEmpty) {
      selectedPrinter.value = BluetoothPrinterDevice(
        name: savedName ?? 'Saved Printer',
        macAddress: savedMac,
      );
    }

    _initPrinterState();
  }

  bool get _isBluetoothSupported =>
      Platform.isAndroid || Platform.isIOS || Platform.isWindows;

  Future<void> _initPrinterState() async {
    if (!_isBluetoothSupported) return;
    await ensurePermissions();
    await refreshConnectionStatus();
    if (autoReconnect.value &&
        selectedPrinter.value != null &&
        !isConnected.value) {
      await connectDevice(selectedPrinter.value!);
    }
  }

  Future<bool> ensurePermissions() async {
    if (!Platform.isAndroid) return true;

    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
    ].request();

    final btConnect = statuses[Permission.bluetoothConnect];
    final btScan = statuses[Permission.bluetoothScan];
    permissionPermanentlyDenied.value =
        (btConnect?.isPermanentlyDenied ?? false) ||
            (btScan?.isPermanentlyDenied ?? false);

    if ((btConnect?.isGranted ?? false) && (btScan?.isGranted ?? false)) {
      return true;
    }

    // Fallback for older Android versions (< Android 12)
    final legacyGranted =
        await PrintBluetoothThermal.isPermissionBluetoothGranted;
    return legacyGranted;
  }

  Future<void> openBluetoothAppSettings() async {
    await openAppSettings();
  }

  Future<void> refreshConnectionStatus() async {
    try {
      bluetoothEnabled.value = await PrintBluetoothThermal.bluetoothEnabled;
      isConnected.value = await PrintBluetoothThermal.connectionStatus;
    } catch (_) {
      isConnected.value = false;
    }
  }

  Future<void> scanPairedDevices() async {
    if (!_isBluetoothSupported) {
      statusMessage.value =
          'Bluetooth thermal printing is supported on Android, iOS, and Windows.';
      return;
    }
    isScanning.value = true;
    statusMessage.value = '';
    try {
      final hasPermission = await ensurePermissions();
      if (!hasPermission) {
        statusMessage.value = 'Bluetooth permission denied.';
        return;
      }

      bluetoothEnabled.value = await PrintBluetoothThermal.bluetoothEnabled;
      if (!bluetoothEnabled.value) {
        statusMessage.value = 'bluetooth_off_msg'.tr;
        devices.clear();
        return;
      }

      final paired = await PrintBluetoothThermal.pairedBluetooths;
      devices.assignAll(
        paired.map(
          (info) => BluetoothPrinterDevice(
            name: info.name.isEmpty ? 'Unknown Printer' : info.name,
            macAddress: info.macAdress,
          ),
        ),
      );

      if (devices.isEmpty) {
        statusMessage.value =
            'No paired Bluetooth printers found. Pair your printer in Android Bluetooth settings first.';
      }
      await refreshConnectionStatus();
    } catch (e) {
      statusMessage.value = 'Failed to scan devices: $e';
    } finally {
      isScanning.value = false;
    }
  }

  List<BluetoothPrinterDevice> get filteredDevices {
    final q = deviceFilter.value.trim().toLowerCase();
    final list = q.isEmpty
        ? devices.toList()
        : devices
            .where((d) =>
                d.name.toLowerCase().contains(q) ||
                d.macAddress.toLowerCase().contains(q))
            .toList();
    // Show printers first, then other Bluetooth devices
    list.sort((a, b) {
      if (a.isPrinter == b.isPrinter) return 0;
      return a.isPrinter ? -1 : 1;
    });
    return list;
  }

  Future<bool> connectDevice(BluetoothPrinterDevice device) async {
    isConnecting.value = true;
    connectingMac.value = device.macAddress;
    statusMessage.value = '';
    try {
      final hasPermission = await ensurePermissions();
      if (!hasPermission) {
        statusMessage.value = 'Bluetooth permission denied.';
        return false;
      }

      bluetoothEnabled.value = await PrintBluetoothThermal.bluetoothEnabled;
      if (!bluetoothEnabled.value) {
        statusMessage.value = 'bluetooth_off_msg'.tr;
        return false;
      }

      if (isConnected.value &&
          selectedPrinter.value?.macAddress != device.macAddress) {
        await PrintBluetoothThermal.disconnect;
      }

      final connected = await PrintBluetoothThermal.connect(
        macPrinterAddress: device.macAddress,
      );
      isConnected.value = connected;
      if (connected) {
        selectedPrinter.value = device;
        await _storage.savePrinter(
          name: device.name,
          mac: device.macAddress,
        );
        statusMessage.value = 'Connected to ${device.name}';
      } else {
        statusMessage.value = 'Could not connect to ${device.name}';
      }
      return connected;
    } catch (e) {
      isConnected.value = false;
      statusMessage.value = 'Connection error: $e';
      return false;
    } finally {
      isConnecting.value = false;
      connectingMac.value = '';
    }
  }

  Future<void> disconnect() async {
    try {
      await PrintBluetoothThermal.disconnect;
    } finally {
      isConnected.value = false;
      statusMessage.value = 'Printer disconnected.';
    }
  }

  Future<void> setPaperSize(int mm) async {
    paperSizeMm.value = mm;
    await _storage.setPaperSizeMm(mm);
  }

  Future<void> setAutoReconnect(bool value) async {
    autoReconnect.value = value;
    await _storage.setAutoReconnect(value);
  }

  PaperSize get _paperSize =>
      paperSizeMm.value == 58 ? PaperSize.mm58 : PaperSize.mm80;

  Future<bool> _ensureConnectedForPrint() async {
    if (!_isBluetoothSupported) {
      statusMessage.value =
          'Bluetooth printing is not supported on Linux desktop. Sale saved.';
      return false;
    }
    await refreshConnectionStatus();
    if (isConnected.value) return true;
    if (autoReconnect.value && selectedPrinter.value != null) {
      return connectDevice(selectedPrinter.value!);
    }
    return false;
  }

  String get _printerAsciiStationName {
    final custom = _storage.customStationName?.trim();
    if (custom != null &&
        custom.isNotEmpty &&
        !RegExp(r'[^\x20-\x7E]').hasMatch(custom)) {
      return custom;
    }
    return AppConstants.defaultStationName;
  }

  String get _printerAsciiStationAddress {
    final custom = _storage.customStationAddress?.trim();
    if (custom != null &&
        custom.isNotEmpty &&
        !RegExp(r'[^\x20-\x7E]').hasMatch(custom)) {
      return custom;
    }
    return AppConstants.defaultStationAddress;
  }

  Future<bool> printTestTicket() async {
    final ready = await _ensureConnectedForPrint();
    if (!ready) {
      statusMessage.value = 'Please connect a printer first.';
      return false;
    }

    final profile = await CapabilityProfile.load();
    final generator = Generator(_paperSize, profile);
    final bytes = <int>[];

    bytes.addAll(generator.reset());
    bytes.addAll(generator.text(
      _printerAsciiStationName,
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
      ),
    ));
    bytes.addAll(generator.text(
      'Printer Test OK (${paperSizeMm.value}mm)',
      styles: const PosStyles(align: PosAlign.center),
    ));
    bytes.addAll(generator.hr());
    bytes.addAll(generator.text(
      'Prodhan Filling Station POS',
      styles: const PosStyles(align: PosAlign.center),
    ));
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());

    return PrintBluetoothThermal.writeBytes(bytes);
  }

  Future<bool> printReceipt({
    required String date,
    required String receiptNo,
    required String carNo,
    required String mainItemLabel,
    required double mainItemQty,
    required double mainItemRate,
    required double mainItemTotal,
    required List<ReceiptExtraLine> extraLines,
    required double grandTotal,
    bool hasMainItem = true,
  }) async {
    final ready = await _ensureConnectedForPrint();
    if (!ready) {
      statusMessage.value = 'Printer not connected. Sale saved without print.';
      return false;
    }

    final profile = await CapabilityProfile.load();
    final generator = Generator(_paperSize, profile);
    final bytes = <int>[];

    bytes.addAll(generator.reset());
    bytes.addAll(generator.text(
      _printerAsciiStationName,
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
      ),
    ));
    bytes.addAll(generator.text(
      _printerAsciiStationAddress,
      styles: const PosStyles(align: PosAlign.center),
    ));
    bytes.addAll(generator.text(
      'Mobile: ${Formatters.toPrinterAscii(_storage.stationPhone)}',
      styles: const PosStyles(align: PosAlign.center),
    ));
    bytes.addAll(generator.hr());
    bytes.addAll(generator.row([
      PosColumn(
        text: 'R.No: ${Formatters.toPrinterAscii(receiptNo)}',
        width: 6,
        styles: const PosStyles(align: PosAlign.left, bold: true),
      ),
      PosColumn(
        text: 'Date: $date',
        width: 6,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]));
    bytes.addAll(generator.text(
      'Car No: ${Formatters.toPrinterAscii(carNo)}',
      styles: const PosStyles(align: PosAlign.left, bold: true),
    ));
    bytes.addAll(generator.hr());

    if (hasMainItem && mainItemTotal > 0) {
      bytes.addAll(generator.row([
        PosColumn(
          text: 'Product',
          width: 5,
          styles: const PosStyles(align: PosAlign.left, bold: true),
        ),
        PosColumn(
          text: 'Qty',
          width: 2,
          styles: const PosStyles(align: PosAlign.center, bold: true),
        ),
        PosColumn(
          text: 'Rate',
          width: 2,
          styles: const PosStyles(align: PosAlign.center, bold: true),
        ),
        PosColumn(
          text: 'Total',
          width: 3,
          styles: const PosStyles(align: PosAlign.right, bold: true),
        ),
      ]));
      bytes.addAll(generator.hr(ch: '-'));
      bytes.addAll(generator.row([
        PosColumn(
          text: Formatters.toPrinterAscii(mainItemLabel),
          width: 5,
          styles: const PosStyles(align: PosAlign.left, bold: true),
        ),
        PosColumn(
          text: mainItemQty.toStringAsFixed(2),
          width: 2,
          styles: const PosStyles(align: PosAlign.center),
        ),
        PosColumn(
          text: mainItemRate.toStringAsFixed(0),
          width: 2,
          styles: const PosStyles(align: PosAlign.center),
        ),
        PosColumn(
          text: mainItemTotal.toStringAsFixed(2),
          width: 3,
          styles: const PosStyles(align: PosAlign.right, bold: true),
        ),
      ]));
      bytes.addAll(generator.hr());
    }

    if (extraLines.isNotEmpty) {
      bytes.addAll(generator.row([
        PosColumn(
          text: 'Extra Item',
          width: 5,
          styles: const PosStyles(align: PosAlign.left, bold: true),
        ),
        PosColumn(
          text: 'Qty',
          width: 2,
          styles: const PosStyles(align: PosAlign.center, bold: true),
        ),
        PosColumn(
          text: 'Price',
          width: 2,
          styles: const PosStyles(align: PosAlign.center, bold: true),
        ),
        PosColumn(
          text: 'Total',
          width: 3,
          styles: const PosStyles(align: PosAlign.right, bold: true),
        ),
      ]));
      bytes.addAll(generator.hr(ch: '-'));

      for (final line in extraLines) {
        bytes.addAll(generator.row([
          PosColumn(
            text: Formatters.toPrinterAscii(line.name),
            width: 5,
            styles: const PosStyles(align: PosAlign.left),
          ),
          PosColumn(
            text: '${line.quantity}',
            width: 2,
            styles: const PosStyles(align: PosAlign.center),
          ),
          PosColumn(
            text: line.unitPrice.toStringAsFixed(0),
            width: 2,
            styles: const PosStyles(align: PosAlign.center),
          ),
          PosColumn(
            text: line.total.toStringAsFixed(2),
            width: 3,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]));
      }
      bytes.addAll(generator.hr());
    }

    bytes.addAll(generator.row([
      PosColumn(
        text: 'GRAND TOTAL',
        width: 6,
        styles: const PosStyles(
          align: PosAlign.left,
          bold: true,
          height: PosTextSize.size2,
        ),
      ),
      PosColumn(
        text: '${grandTotal.toStringAsFixed(2)} TK',
        width: 6,
        styles: const PosStyles(
          align: PosAlign.right,
          bold: true,
          height: PosTextSize.size2,
        ),
      ),
    ]));
    bytes.addAll(generator.hr(ch: '='));
    bytes.addAll(generator.text(
      'Thank you! Drive safely.',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    ));
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());

    return PrintBluetoothThermal.writeBytes(bytes);
  }

  Future<bool> printSalesReport({
    required String periodTitle,
    required double totalRevenue,
    required int receiptCount,
    required double totalFuelLiters,
    required Map<String, double> productBreakdown,
    required Map<String, double> shiftBreakdown,
  }) async {
    final ready = await _ensureConnectedForPrint();
    if (!ready) {
      statusMessage.value = 'Please connect a POS printer first.';
      return false;
    }

    final profile = await CapabilityProfile.load();
    final generator = Generator(_paperSize, profile);
    final bytes = <int>[];

    bytes.addAll(generator.reset());
    bytes.addAll(generator.text(
      _printerAsciiStationName,
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
      ),
    ));
    bytes.addAll(generator.text(
      'SALES REPORT: ${Formatters.toPrinterAscii(periodTitle)}',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    ));
    bytes.addAll(generator.hr());
    bytes.addAll(generator.row([
      PosColumn(text: 'Total Receipts:', width: 7),
      PosColumn(
        text: '$receiptCount',
        width: 5,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]));
    bytes.addAll(generator.row([
      PosColumn(text: 'Total Fuel (Ltr):', width: 7),
      PosColumn(
        text: totalFuelLiters.toStringAsFixed(2),
        width: 5,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]));
    bytes.addAll(generator.row([
      PosColumn(
        text: 'TOTAL SALES:',
        width: 6,
        styles: const PosStyles(bold: true),
      ),
      PosColumn(
        text: '${totalRevenue.toStringAsFixed(2)} TK',
        width: 6,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]));

    if (productBreakdown.isNotEmpty) {
      bytes.addAll(generator.hr(ch: '-'));
      bytes.addAll(generator.text(
        'Product Breakdown',
        styles: const PosStyles(bold: true),
      ));
      for (final entry in productBreakdown.entries) {
        bytes.addAll(generator.row([
          PosColumn(
            text: Formatters.toPrinterAscii(entry.key),
            width: 7,
          ),
          PosColumn(
            text: '${entry.value.toStringAsFixed(2)} TK',
            width: 5,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]));
      }
    }

    if (shiftBreakdown.isNotEmpty) {
      bytes.addAll(generator.hr(ch: '-'));
      bytes.addAll(generator.text(
        'Shift Breakdown',
        styles: const PosStyles(bold: true),
      ));
      for (final entry in shiftBreakdown.entries) {
        bytes.addAll(generator.row([
          PosColumn(
            text: Formatters.toPrinterAscii(entry.key),
            width: 7,
          ),
          PosColumn(
            text: '${entry.value.toStringAsFixed(2)} TK',
            width: 5,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]));
      }
    }

    bytes.addAll(generator.hr(ch: '='));
    bytes.addAll(generator.text(
      'Printed: ${Formatters.formatDisplayDate(DateTime.now())}',
      styles: const PosStyles(align: PosAlign.center),
    ));
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());

    return PrintBluetoothThermal.writeBytes(bytes);
  }
}
