import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_colors.dart';
import 'package:flingstation2/core/constants/app_constants.dart';
import 'package:flingstation2/core/storage/storage_service.dart';
import 'package:flingstation2/core/utils/app_snackbar.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/core/widgets/dotted_wave_background.dart';
import 'package:flingstation2/core/widgets/gradient_app_bar.dart';
import 'package:flingstation2/features/printer/presentation/controllers/printer_controller.dart';
import 'package:flingstation2/features/receipt/data/models/sell_record.dart';
import 'package:flingstation2/features/receipt/presentation/controllers/receipt_controller.dart';
import 'package:flingstation2/features/receipt/presentation/widgets/extra_item_selector.dart';
import 'package:flingstation2/features/receipt/presentation/widgets/receipt_preview_dialog.dart';

class ReceiptFormPage extends StatefulWidget {
  final String productKey;
  final SellRecord? existingSale;

  const ReceiptFormPage({
    super.key,
    required this.productKey,
    this.existingSale,
  });

  @override
  State<ReceiptFormPage> createState() => _ReceiptFormPageState();
}

class _ReceiptFormPageState extends State<ReceiptFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final ReceiptController _controller;
  final StorageService _storage = Get.find<StorageService>();
  final PrinterController _printerController = Get.find<PrinterController>();

  @override
  void initState() {
    super.initState();
    _controller = Get.put(ReceiptController());
    _controller.initForReceipt(
      key: widget.productKey,
      sale: widget.existingSale,
    );
  }

  @override
  void dispose() {
    Get.delete<ReceiptController>();
    super.dispose();
  }

  Future<void> _openEditRateDialog() async {
    if (_controller.isViewOnly || _controller.isOthersOnly) return;
    await Get.dialog(
      _EditSavedRateDialog(
        productLabel: _controller.displayProductLabel,
        initialRate: _controller.currentUnitRate,
        onSave: (newRate) async {
          await _controller.updateSavedProductRate(newRate);
          if (!mounted) return;
          AppSnackbar.show(
            context: context,
            title: 'updated'.tr,
            message: 'rate_updated_msg'.trParams({
              'name': _controller.displayProductLabel,
              'price': newRate.toStringAsFixed(2),
            }),
          );
        },
      ),
    );
  }

  Future<void> _pickDate() async {
    if (_controller.isViewOnly) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _controller.selectedDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _controller.selectedDate.value = picked;
    }
  }

  void _openReceiptPreview() {
    if (_controller.grandTotal.value <= 0) {
      AppSnackbar.show(
        context: context,
        title: 'empty_receipt_title'.tr,
        message: 'empty_receipt_msg'.tr,
        isError: true,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => ReceiptPreviewDialog(
        data: _controller.buildExportData(),
        onPrintPos: _controller.printCurrentReceipt,
      ),
    );
  }

  Future<void> _submit({required bool saveToDb}) async {
    if (saveToDb && !(_formKey.currentState?.validate() ?? false)) return;

    if (_controller.grandTotal.value <= 0) {
      AppSnackbar.show(
        context: context,
        title: 'empty_receipt_title'.tr,
        message: 'empty_receipt_msg'.tr,
        isError: true,
      );
      return;
    }

    final printed = await _controller.saveAndPrint(saveToDb: saveToDb);
    if (!mounted) return;

    if (saveToDb) {
      Get.back();
      AppSnackbar.show(
        title: printed ? 'saved_and_printed'.tr : 'saved_not_printed'.tr,
        message: printed
            ? 'saved_printed_msg'.trParams({'no': _controller.receiptNo.value})
            : _printerController.statusMessage.value.isNotEmpty
                ? _printerController.statusMessage.value
                : 'saved_no_printer_msg'.trParams(
                    {'no': _controller.receiptNo.value},
                  ),
      );
    } else {
      AppSnackbar.show(
        context: context,
        title: printed ? 'reprinted'.tr : 'print_failed'.tr,
        message: printed
            ? 'reprint_sent_msg'.trParams({'no': _controller.receiptNo.value})
            : _printerController.statusMessage.value,
        isError: !printed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isViewOnly = _controller.isViewOnly;
    final productAccent =
        AppConstants.findMainProduct(widget.productKey)?.cardColor ??
            AppColors.primary;

    return Scaffold(
      appBar: GradientAppBar(
        title: _storage.stationName,
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: 'preview_receipt'.tr,
            onPressed: _openReceiptPreview,
          ),
        ],
      ),
      body: DottedWaveBackground(
        child: Form(
          key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Obx(() => Text(
                          'receipt_no'.trParams(
                            {'no': _controller.receiptNo.value},
                          ),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: productAccent,
                          ),
                        )),
                    Obx(() {
                      final pickedDate = _controller.selectedDate.value;
                      final dateText = widget.existingSale?.date ??
                          Formatters.formatDisplayDate(pickedDate);
                      return InkWell(
                        onTap: isViewOnly ? null : _pickDate,
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              dateText,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _controller.carNoController,
              enabled: !isViewOnly,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: 'car_no_label'.tr,
                hintText: 'car_no_hint'.tr,
                prefixIcon: const Icon(Icons.directions_car_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'car_no_error'.tr;
                }
                return null;
              },
            ),
            if (!_controller.isOthersOnly) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _controller.displayProductLabel,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: productAccent,
                            ),
                          ),
                          Obx(() {
                            final rate = _controller.useCustomRate.value
                                ? _controller.customRate.value
                                : _controller.currentUnitRate;
                            return InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: isViewOnly ? null : _openEditRateDialog,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: productAccent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'rate_badge'.trParams({
                                        'price':
                                            Formatters.formatCurrency(rate),
                                      }),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: productAccent,
                                      ),
                                    ),
                                    if (!isViewOnly) ...[
                                      const SizedBox(width: 5),
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 15,
                                        color: productAccent,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _controller.quantityController,
                              enabled: !isViewOnly,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: 'qty_ltr'.tr,
                              ),
                              onChanged: _controller.onQuantityChanged,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _controller.mainPriceController,
                              enabled: !isViewOnly,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: InputDecoration(
                                labelText: 'amount_tk'.tr,
                              ),
                              onChanged: _controller.onMainPriceChanged,
                            ),
                          ),
                        ],
                      ),
                      if (!isViewOnly) ...[
                        const SizedBox(height: 10),
                        Obx(() {
                          final isCustom = _controller.useCustomRate.value;
                          return Column(
                            children: [
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                title: Text(
                                  'custom_rate_this_sale'.tr,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                value: isCustom,
                                activeThumbColor: productAccent,
                                onChanged: _controller.toggleCustomRate,
                              ),
                              if (isCustom)
                                TextFormField(
                                  controller: _controller.customRateController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: 'custom_rate_label'.tr,
                                    prefixIcon: const Icon(Icons.edit_note),
                                    isDense: true,
                                  ),
                                  onChanged: _controller.onCustomRateChanged,
                                ),
                            ],
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            ExtraItemSelector(
              receiptController: _controller,
              readOnly: isViewOnly,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [productAccent, AppColors.primaryLight],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'grand_total'.tr,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            Formatters.formatCurrency(
                              _controller.grandTotal.value,
                            ),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _openReceiptPreview,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text('preview_receipt'.tr),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: productAccent, width: 1.5),
                foregroundColor: productAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() => ElevatedButton.icon(
                  onPressed: _controller.isSubmitting.value
                      ? null
                      : () => _submit(saveToDb: !isViewOnly),
                  icon: Icon(isViewOnly ? Icons.print : Icons.print_outlined),
                  label: Text(
                    _controller.isSubmitting.value
                        ? 'processing'.tr
                        : (isViewOnly
                            ? 'reprint_receipt'.tr
                            : 'print_and_save'.tr),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                )),
          ],
        ),
      ),
    ),
    );
  }
}

class _EditSavedRateDialog extends StatefulWidget {
  final String productLabel;
  final double initialRate;
  final Future<void> Function(double newRate) onSave;

  const _EditSavedRateDialog({
    required this.productLabel,
    required this.initialRate,
    required this.onSave,
  });

  @override
  State<_EditSavedRateDialog> createState() => _EditSavedRateDialogState();
}

class _EditSavedRateDialogState extends State<_EditSavedRateDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _rateCtrl;

  @override
  void initState() {
    super.initState();
    _rateCtrl =
        TextEditingController(text: widget.initialRate.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _rateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'update_rate_title'.trParams({'name': widget.productLabel}),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _rateCtrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'item_price_label'.tr,
            prefixIcon: const Icon(Icons.attach_money),
          ),
          validator: (v) {
            final parsed = double.tryParse(v?.trim() ?? '');
            if (parsed == null || parsed <= 0) {
              return 'valid_price_error'.tr;
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('cancel'.tr),
        ),
        ElevatedButton(
          onPressed: () async {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final newRate = double.parse(_rateCtrl.text.trim());
            Navigator.of(context).pop();
            await widget.onSave(newRate);
          },
          child: Text('save_rate'.tr),
        ),
      ],
    );
  }
}
