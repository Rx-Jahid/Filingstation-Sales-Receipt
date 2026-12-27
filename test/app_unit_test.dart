import 'package:flutter_test/flutter_test.dart';
import 'package:flingstation2/core/constants/app_constants.dart';
import 'package:flingstation2/core/localization/app_translations.dart';
import 'package:flingstation2/core/localization/receipt_localizer.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/features/printer/data/models/bluetooth_printer.dart';
import 'package:flingstation2/features/printer/presentation/controllers/printer_controller.dart';
import 'package:flingstation2/features/products/data/models/extra_item.dart';
import 'package:flingstation2/features/receipt/data/models/extra_sell_record.dart';
import 'package:flingstation2/features/receipt/data/models/sell_record.dart';
import 'package:flingstation2/features/receipt/data/services/receipt_export_service.dart';
import 'package:flingstation2/features/shifts/data/models/shift_model.dart';

void main() {
  group('AppConstants', () {
    test('contains Octane, Petrol, Diesel, and Loose Mobil main products', () {
      final keys = AppConstants.mainProducts.map((p) => p.key).toList();
      expect(keys, ['octane', 'petrol', 'diesel', 'loose_mobil']);
      expect(
        AppConstants.findMainProduct('loose_mobil')?.fallbackLabel,
        'LOOSE MOBIL',
      );
    });

    test('contains default extra items', () {
      expect(AppConstants.defaultExtraItems, isNotEmpty);
    });
  });

  group('Models serialization', () {
    test('ExtraItem toMap/fromMap and equality', () {
      const item = ExtraItem(exid: 1, name: 'Mobil Super 4T (1L)', price: 550);
      final roundTrip = ExtraItem.fromMap(item.toMap());
      expect(roundTrip, equals(item));
    });

    test('SellRecord toMap/fromMap', () {
      const record = SellRecord(
        id: 5,
        date: '20/12/2026',
        dateIso: '2026-12-20T10:00:00.000',
        receiptNo: '1001',
        carNo: 'DHAKA-1234',
        mainItemName: 'loose_mobil',
        mainItemRate: 450,
        mainItemQuantity: 2,
        mainItemTotalPrice: 900,
        grandTotal: 1450,
      );
      final roundTrip = SellRecord.fromMap(record.toMap());
      expect(roundTrip.id, 5);
      expect(roundTrip.carNo, 'DHAKA-1234');
      expect(roundTrip.mainItemName, 'loose_mobil');
      expect(roundTrip.grandTotal, 1450);
    });

    test('ExtraSellRecord toMap/fromMap', () {
      const record = ExtraSellRecord(
        sellexid: 3,
        date: '20/12/2026',
        receiptNo: '1001',
        itemName: 'Mobil Super 4T (1L)',
        itemPrice: 550,
        itemTotal: 550,
      );
      final roundTrip = ExtraSellRecord.fromMap(record.toMap());
      expect(roundTrip.sellexid, 3);
      expect(roundTrip.itemName, 'Mobil Super 4T (1L)');
      expect(roundTrip.itemTotal, 550);
    });

    test('ShiftModel toMap/fromMap and equality', () {
      const shift = ShiftModel(
        id: 'shift_1',
        name: 'Morning Shift',
        startTime: '06:00 AM',
        endTime: '02:00 PM',
        cashierName: 'Rahim',
      );
      final roundTrip = ShiftModel.fromMap(shift.toMap());
      expect(roundTrip, equals(shift));
      expect(roundTrip.timeRange, '06:00 AM - 02:00 PM');
    });

    test('BluetoothPrinterDevice detects printers vs non-printers', () {
      const pos = BluetoothPrinterDevice(
          name: 'XP-58IIH Printer', macAddress: '00:11:22:33:44:55');
      const earbuds = BluetoothPrinterDevice(
          name: 'Redmi Buds 4', macAddress: 'AA:BB:CC:DD:EE:FF');
      expect(pos.isPrinter, isTrue);
      expect(earbuds.isPrinter, isFalse);
    });
  });

  group('Formatters', () {
    test('formats date, currency, and printer ASCII', () {
      expect(Formatters.formatDisplayDate(DateTime(2026, 12, 20)), '20/12/2026');
      expect(Formatters.formatCurrency(125.5), '125.50 TK');
      expect(Formatters.toPrinterAscii('Car ঢাকা 123'), 'Car ???? 123');
    });
  });

  group('Localization & PDF Export', () {
    test('AppTranslations has both bn_BD and en_US keys', () {
      final translations = AppTranslations().keys;
      expect(translations['bn_BD']?['product_loose_mobil'], 'লুজ মবিল');
      expect(translations['en_US']?['product_loose_mobil'], 'LOOSE MOBIL');
      expect(
        translations['bn_BD']!.keys.toSet(),
        equals(translations['en_US']!.keys.toSet()),
      );
    });

    test('ReceiptExportService generates non-empty POS PDF bytes', () async {
      expect(ReceiptLocalizer.tr('grand_total', 'bn'), 'সর্বমোট');
      expect(ReceiptLocalizer.tr('grand_total', 'en'), 'GRAND TOTAL');
      final bytes = await ReceiptExportService.buildPosReceiptPdf(
        const ReceiptExportData(
          stationName: 'PRODHAN CNG & FILLING STATION',
          stationAddress: 'Narayanganj',
          stationPhone: '+8801304430010',
          date: '20/12/2026',
          receiptNo: '1001',
          carNo: 'DHAKA-1234',
          productKey: 'loose_mobil',
          mainItemLabel: 'LOOSE MOBIL',
          mainItemQty: 2,
          mainItemRate: 450,
          mainItemTotal: 900,
          hasMainItem: true,
          extraLines: [
            ReceiptExtraLine(
              name: 'Mobil Super 4T',
              quantity: 1,
              unitPrice: 550,
            ),
          ],
          grandTotal: 1450,
          paperSizeMm: 80,
          receiptLanguage: 'en',
        ),
      );
      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');

      final bnBytes = await ReceiptExportService.buildSalesReportA4Pdf(
        stationName: 'প্রধান সিএনজি ও ফিলিং স্টেশন',
        stationAddress: 'ডি এন রোড পঞ্চবটি, ফতুল্লা, নারায়ণগঞ্জ',
        stationPhone: '+8801304430010',
        periodTitle: '27/12/2026',
        totalRevenue: 2500,
        receiptCount: 4,
        totalFuelLiters: 20,
        productBreakdown: const {'অকটেন': 1500, 'লুজ মবিল': 1000},
        shiftBreakdown: const {'সকাল শিফট': 2500},
        languageCode: 'bn',
      );
      expect(bnBytes, isNotEmpty);
      expect(String.fromCharCodes(bnBytes.take(4)), '%PDF');
    });

    test('ReceiptExportService generates non-empty A4 Sales Report PDF bytes',
        () async {
      final bytes = await ReceiptExportService.buildSalesReportA4Pdf(
        stationName: 'PRODHAN CNG & FILLING STATION',
        stationAddress: 'Narayanganj',
        stationPhone: '+8801304430010',
        periodTitle: '20/12/2026',
        totalRevenue: 2500,
        receiptCount: 4,
        totalFuelLiters: 20,
        productBreakdown: const {'OCTANE': 1500, 'LOOSE MOBIL': 1000},
        shiftBreakdown: const {'Morning Shift': 2500},
        languageCode: 'en',
      );
      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');

      final bnBytes = await ReceiptExportService.buildSalesReportA4Pdf(
        stationName: 'প্রধান সিএনজি ও ফিলিং স্টেশন',
        stationAddress: 'ডি এন রোড পঞ্চবটি, ফতুল্লা, নারায়ণগঞ্জ',
        stationPhone: '+8801304430010',
        periodTitle: '27/12/2026',
        totalRevenue: 2500,
        receiptCount: 4,
        totalFuelLiters: 20,
        productBreakdown: const {'অকটেন': 1500, 'লুজ মবিল': 1000},
        shiftBreakdown: const {'সকাল শিফট': 2500},
        languageCode: 'bn',
      );
      expect(bnBytes, isNotEmpty);
      expect(String.fromCharCodes(bnBytes.take(4)), '%PDF');
    });
  });
}
