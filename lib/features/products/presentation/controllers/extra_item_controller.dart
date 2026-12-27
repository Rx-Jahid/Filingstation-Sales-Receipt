import 'package:get/get.dart';
import 'package:flingstation2/features/products/data/models/extra_item.dart';
import 'package:flingstation2/features/products/data/repositories/extra_item_repository.dart';

class ExtraItemController extends GetxController {
  final ExtraItemRepository _repository = ExtraItemRepository();

  final RxList<ExtraItem> extraItems = <ExtraItem>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadExtraItems();
  }

  Future<void> loadExtraItems() async {
    isLoading.value = true;
    try {
      final items = await _repository.getAll();
      extraItems.assignAll(items);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addExtraItem({
    required String name,
    required double price,
  }) async {
    await _repository.insert(ExtraItem(name: name.trim(), price: price));
    await loadExtraItems();
  }

  Future<void> updateExtraItem(ExtraItem item) async {
    await _repository.update(item);
    await loadExtraItems();
  }

  Future<void> deleteExtraItem(int id) async {
    await _repository.delete(id);
    await loadExtraItems();
  }
}
