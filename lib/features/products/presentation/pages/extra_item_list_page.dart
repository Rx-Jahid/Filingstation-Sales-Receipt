import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/core/widgets/dotted_wave_background.dart';
import 'package:flingstation2/core/widgets/gradient_app_bar.dart';
import 'package:flingstation2/features/products/presentation/controllers/extra_item_controller.dart';
import 'package:flingstation2/features/products/presentation/pages/extra_item_form_page.dart';

class ExtraItemListPage extends StatelessWidget {
  const ExtraItemListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExtraItemController>();

    return Scaffold(
      appBar: GradientAppBar(title: 'extra_products_list_title'.tr),
      body: DottedWaveBackground(
        child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.extraItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.oil_barrel_outlined,
                    size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text('no_extra_added'.tr),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => Get.to(() => const ExtraItemFormPage()),
                  icon: const Icon(Icons.add),
                  label: Text('add_first_item'.tr),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: controller.extraItems.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final item = controller.extraItems[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.deepPurple.shade50,
                  child: const Icon(
                    Icons.oil_barrel_outlined,
                    color: Colors.deepPurple,
                  ),
                ),
                title: Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(Formatters.formatCurrency(item.price)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Colors.indigo),
                      onPressed: () =>
                          Get.to(() => ExtraItemFormPage(item: item)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () async {
                        if (item.exid == null) return;
                        final confirm = await Get.dialog<bool>(
                          AlertDialog(
                            title: Text('delete_item_title'.tr),
                            content: Text(
                              'delete_item_msg'.trParams({'name': item.name}),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(result: false),
                                child: Text('cancel'.tr),
                              ),
                              TextButton(
                                onPressed: () => Get.back(result: true),
                                child: Text(
                                  'delete'.tr,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await controller.deleteExtraItem(item.exid!);
                        }
                      },
                    ),
                  ],
                ),
                onTap: () => Get.to(() => ExtraItemFormPage(item: item)),
              ),
            );
          },
        );
      }),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const ExtraItemFormPage()),
        icon: const Icon(Icons.add),
        label: Text('add_item'.tr),
      ),
    );
  }
}
