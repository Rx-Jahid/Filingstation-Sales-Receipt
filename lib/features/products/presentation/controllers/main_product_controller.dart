import 'package:get/get.dart';
import 'package:flingstation2/core/constants/app_constants.dart';
import 'package:flingstation2/core/storage/storage_service.dart';

class MainProductController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  final RxMap<String, double> prices = <String, double>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadPrices();
  }

  void loadPrices() {
    final loaded = <String, double>{};
    for (final product in AppConstants.mainProducts) {
      loaded[product.key] = _storage.getMainProductPrice(product.key);
    }
    prices.assignAll(loaded);
  }

  double getPrice(String key) {
    return prices[key] ?? _storage.getMainProductPrice(key);
  }

  Future<void> updatePrice(String key, double newPrice) async {
    await _storage.setMainProductPrice(key, newPrice);
    prices[key] = newPrice;
  }
}
