import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_colors.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/features/products/data/models/extra_item.dart';
import 'package:flingstation2/features/products/presentation/controllers/extra_item_controller.dart';
import 'package:flingstation2/features/receipt/presentation/controllers/receipt_controller.dart';

class ExtraItemSelector extends StatelessWidget {
  final ReceiptController receiptController;
  final bool readOnly;

  const ExtraItemSelector({
    super.key,
    required this.receiptController,
    this.readOnly = false,
  });

  Future<void> _openSearchablePicker(
    BuildContext context,
    int lineIndex,
    List<ExtraItem> catalog,
  ) async {
    final picked = await showDialog<ExtraItem>(
      context: context,
      builder: (_) => _SearchableExtraItemDialog(items: catalog),
    );
    if (picked != null) {
      receiptController.updateExtraItemAt(lineIndex, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final extraItemController = Get.find<ExtraItemController>();

    return Obx(() {
      final catalog = extraItemController.extraItems;
      final lines = receiptController.selectedExtraLines;

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'extra_products_title'.tr,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (!readOnly)
                    ElevatedButton.icon(
                      onPressed: () async {
                        final newIndex = receiptController.addExtraItemLine();
                        if (newIndex >= 0 && context.mounted) {
                          await _openSearchablePicker(
                            context,
                            newIndex,
                            catalog.toList(),
                          );
                        }
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: Text('add_btn'.tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryLight,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                ],
              ),
              if (lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    readOnly
                        ? 'no_extra_in_receipt'.tr
                        : 'tap_add_extra'.tr,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 12),
                  itemCount: lines.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final line = lines[index];
                    final selectedItem = line.item;

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFD5B0C4),
                          width: 1.1,
                        ),
                      ),
                      child: readOnly
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${selectedItem?.name ?? '-'} × ${line.quantity}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  Formatters.formatCurrency(line.subtotal),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => _openSearchablePicker(
                                    context,
                                    index,
                                    catalog.toList(),
                                  ),
                                  child: InputDecorator(
                                    decoration: InputDecoration(
                                      labelText: 'select_item'.tr,
                                      isDense: true,
                                      filled: true,
                                      fillColor: Colors.white,
                                      prefixIcon: const Icon(
                                        Icons.oil_barrel_outlined,
                                        color: AppColors.primary,
                                        size: 20,
                                      ),
                                      suffixIcon: const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    child: Text(
                                      selectedItem != null
                                          ? '${selectedItem.name}  •  ${selectedItem.price.toStringAsFixed(0)} TK'
                                          : 'select_item'.tr,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: selectedItem != null
                                            ? AppColors.textPrimary
                                            : AppColors.textTertiary,
                                        fontWeight: selectedItem != null
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border:
                                            Border.all(color: AppColors.border),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            icon: const Icon(
                                                Icons.remove_rounded,
                                                size: 18),
                                            onPressed: () => receiptController
                                                .updateExtraQuantityAt(
                                                    index, -1),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8),
                                            child: Text(
                                              '${line.quantity}',
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            icon: const Icon(Icons.add_rounded,
                                                size: 18),
                                            onPressed: () => receiptController
                                                .updateExtraQuantityAt(
                                                    index, 1),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        Formatters.formatCurrency(
                                            line.subtotal),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => receiptController
                                          .removeExtraItemAt(index),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                    );
                  },
                ),
              if (lines.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'extra_subtotal'.tr,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      Formatters.formatCurrency(
                        receiptController.extraTotal.value,
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}

class _SearchableExtraItemDialog extends StatefulWidget {
  final List<ExtraItem> items;

  const _SearchableExtraItemDialog({required this.items});

  @override
  State<_SearchableExtraItemDialog> createState() =>
      _SearchableExtraItemDialogState();
}

class _SearchableExtraItemDialogState
    extends State<_SearchableExtraItemDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.items
        : widget.items
            .where((item) => item.name.toLowerCase().contains(q))
            .toList();

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 540),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                gradient: AppColors.headerGradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.oil_barrel_outlined, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'select_item'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'search_extra_hint'.tr,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Flexible(
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(28),
                      child: Text(
                        'no_matching_items'.tr,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.of(context).pop(item),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1.1,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppColors.primaryLight
                                      .withValues(alpha: 0.14),
                                  child: const Icon(
                                    Icons.oil_barrel_outlined,
                                    color: AppColors.primary,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    Formatters.formatCurrency(item.price),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
