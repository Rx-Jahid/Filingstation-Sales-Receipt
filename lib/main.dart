import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flingstation2/app.dart';
import 'package:flingstation2/core/database/database_helper.dart';
import 'package:flingstation2/core/storage/storage_service.dart';
import 'package:flingstation2/features/printer/presentation/controllers/printer_controller.dart';
import 'package:flingstation2/features/products/presentation/controllers/extra_item_controller.dart';
import 'package:flingstation2/features/products/presentation/controllers/main_product_controller.dart';
import 'package:flingstation2/features/sales_history/presentation/controllers/sales_history_controller.dart';
import 'package:flingstation2/features/shifts/presentation/controllers/shift_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isLinux || Platform.isWindows)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await Get.putAsync<StorageService>(() => StorageService().init());
  await DatabaseHelper.instance.database;

  Get.put(MainProductController());
  Get.put(ExtraItemController());
  Get.put(PrinterController());
  Get.put(ShiftController());
  Get.put(SalesHistoryController());

  runApp(const FillingStationApp());
}
