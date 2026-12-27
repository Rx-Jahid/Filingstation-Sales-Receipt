import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/utils/app_snackbar.dart';
import 'package:flingstation2/core/widgets/gradient_app_bar.dart';
import 'package:flingstation2/features/products/data/models/extra_item.dart';
import 'package:flingstation2/features/products/presentation/controllers/extra_item_controller.dart';

class ExtraItemFormPage extends StatefulWidget {
  final ExtraItem? item;

  const ExtraItemFormPage({super.key, this.item});

  @override
  State<ExtraItemFormPage> createState() => _ExtraItemFormPageState();
}

class _ExtraItemFormPageState extends State<ExtraItemFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  final ExtraItemController _controller = Get.find<ExtraItemController>();

  bool get _isEditing => widget.item?.exid != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _priceController = TextEditingController(
      text: widget.item != null ? widget.item!.price.toStringAsFixed(2) : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;

    if (_isEditing) {
      await _controller.updateExtraItem(
        widget.item!.copyWith(name: name, price: price),
      );
    } else {
      await _controller.addExtraItem(name: name, price: price);
    }
    Get.back();
    AppSnackbar.show(
      title: _isEditing ? 'updated'.tr : 'added'.tr,
      message: '$name (${price.toStringAsFixed(2)} TK)',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: _isEditing ? 'update_extra_item'.tr : 'add_extra_item'.tr,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'item_name_label'.tr,
                hintText: 'item_name_hint'.tr,
                prefixIcon: const Icon(Icons.oil_barrel_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'item_name_error'.tr;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'item_price_label'.tr,
                prefixIcon: const Icon(Icons.attach_money),
              ),
              validator: (value) {
                final parsed = double.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'valid_price_error'.tr;
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(_isEditing ? 'update_extra_item'.tr : 'add_item'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
