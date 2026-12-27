import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_constants.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/core/widgets/dotted_wave_background.dart';
import 'package:flingstation2/core/widgets/gradient_app_bar.dart';
import 'package:flingstation2/features/products/presentation/controllers/main_product_controller.dart';
import 'package:flingstation2/features/products/presentation/pages/main_product_form_page.dart';

class MainProductListPage extends StatelessWidget {
  const MainProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MainProductController>();

    return Scaffold(
      appBar: GradientAppBar(title: 'main_products_rates_title'.tr),
      body: DottedWaveBackground(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: AppConstants.mainProducts.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final product = AppConstants.mainProducts[index];

            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [product.cardColor, product.accentColor],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: Icon(product.icon, color: Colors.white, size: 28),
                ),
                title: Text(
                  product.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Obx(() {
                  final price = controller.getPrice(product.key);
                  return Text(
                    'rate_per_unit'.trParams({
                      'price': Formatters.formatCurrency(price),
                      'unit': product.unit,
                    }),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                    ),
                  );
                }),
                trailing: const Icon(
                  Icons.edit_outlined,
                  color: Colors.white,
                ),
                onTap: () => Get.to(
                  () => MainProductFormPage(product: product),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
