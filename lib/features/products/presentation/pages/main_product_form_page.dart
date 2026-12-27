import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_constants.dart';
import 'package:flingstation2/core/utils/app_snackbar.dart';
import 'package:flingstation2/core/widgets/gradient_app_bar.dart';
import 'package:flingstation2/features/products/presentation/controllers/main_product_controller.dart';

class MainProductFormPage extends StatefulWidget {
  final MainProductConfig product;

  const MainProductFormPage({super.key, required this.product});

  @override
  State<MainProductFormPage> createState() => _MainProductFormPageState();
}

class _MainProductFormPageState extends State<MainProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _priceController;
  final MainProductController _controller = Get.find<MainProductController>();

  @override
  void initState() {
    super.initState();
    final currentPrice = _controller.getPrice(widget.product.key);
    _priceController = TextEditingController(
      text: currentPrice.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final parsed = double.tryParse(_priceController.text.trim()) ?? 0.0;
    await _controller.updatePrice(widget.product.key, parsed);
    Get.back();
    AppSnackbar.show(
      title: 'updated'.tr,
      message: 'rate_updated_msg'.trParams({
        'name': widget.product.label,
        'price': parsed.toStringAsFixed(2),
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'update_rate_title'.trParams({'name': widget.product.label}),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: widget.product.cardColor,
              child: ListTile(
                leading: Icon(widget.product.icon, color: Colors.white, size: 32),
                title: Text(
                  widget.product.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  'unit_label'.trParams({'unit': widget.product.unit}),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'price_per_unit_label'
                    .trParams({'unit': widget.product.unit}),
                prefixIcon: const Icon(Icons.attach_money),
              ),
              validator: (value) {
                final parsed = double.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed < 0) {
                  return 'valid_price_error'.tr;
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text('save_rate'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.product.cardColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
