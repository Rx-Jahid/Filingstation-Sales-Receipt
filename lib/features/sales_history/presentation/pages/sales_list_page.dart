import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_colors.dart';
import 'package:flingstation2/core/constants/app_constants.dart';
import 'package:flingstation2/core/storage/storage_service.dart';
import 'package:flingstation2/core/utils/app_snackbar.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/features/printer/presentation/controllers/printer_controller.dart';
import 'package:flingstation2/features/receipt/data/services/receipt_export_service.dart';
import 'package:flingstation2/features/receipt/presentation/pages/receipt_form_page.dart';
import 'package:flingstation2/features/sales_history/presentation/controllers/sales_history_controller.dart';
import 'package:flingstation2/features/shifts/presentation/controllers/shift_controller.dart';

class SalesListPage extends StatelessWidget {
  const SalesListPage({super.key});

  String _productLabel(String key) {
    if (key == AppConstants.othersKey) return 'product_others'.tr;
    return AppConstants.findMainProduct(key)?.label ?? key.toUpperCase();
  }

  String _periodTitle(SalesHistoryController controller) {
    final d = controller.selectedReportDate.value;
    switch (controller.reportFilter.value) {
      case SalesReportFilter.today:
        return Formatters.formatDisplayDate(d);
      case SalesReportFilter.month:
        return '${d.month.toString().padLeft(2, '0')}/${d.year}';
      case SalesReportFilter.all:
        return 'filter_all'.tr;
    }
  }

  Future<void> _pickReportDate(
    BuildContext context,
    SalesHistoryController controller,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedReportDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.selectedReportDate.value = picked;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SalesHistoryController>();
    final shiftController = Get.find<ShiftController>();
    final printerController = Get.find<PrinterController>();
    final storage = Get.find<StorageService>();

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final items = controller.filteredSales;
      final breakdown = controller.productBreakdown;
      final shiftBreakdown = controller.shiftBreakdown;
      final shifts = shiftController.shifts;

      return RefreshIndicator(
        onRefresh: controller.loadSales,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
          children: [
            // Flashy Sales Report Summary Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.headerGradient,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryDark.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'sales_report_title'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _pickReportDate(context, controller),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                color: Colors.white,
                                size: 14,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _periodTitle(controller),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      _FilterChipButton(
                        label: 'filter_today'.tr,
                        selected:
                            controller.reportFilter.value == SalesReportFilter.today,
                        onTap: () =>
                            controller.setReportFilter(SalesReportFilter.today),
                      ),
                      _FilterChipButton(
                        label: 'filter_month'.tr,
                        selected:
                            controller.reportFilter.value == SalesReportFilter.month,
                        onTap: () =>
                            controller.setReportFilter(SalesReportFilter.month),
                      ),
                      _FilterChipButton(
                        label: 'filter_all'.tr,
                        selected:
                            controller.reportFilter.value == SalesReportFilter.all,
                        onTap: () =>
                            controller.setReportFilter(SalesReportFilter.all),
                      ),
                    ],
                  ),
                  if (shiftController.shiftEnabled.value &&
                      shifts.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChipButton(
                            label: 'all_shifts'.tr,
                            selected:
                                controller.selectedShiftIdFilter.value.isEmpty,
                            onTap: () => controller.setShiftFilter(''),
                          ),
                          ...shifts.map((s) {
                            return Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: _FilterChipButton(
                                label: s.name,
                                selected:
                                    controller.selectedShiftIdFilter.value ==
                                        s.id,
                                onTap: () => controller.setShiftFilter(s.id),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _ReportMetricBox(
                          label: 'total_revenue'.tr,
                          value: Formatters.formatCurrency(
                            controller.reportTotalRevenue,
                          ),
                          color: AppColors.cream,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ReportMetricBox(
                          label: 'total_orders'.tr,
                          value: '${controller.reportSales.length}',
                          color: AppColors.goldAccent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ReportMetricBox(
                          label: 'total_fuel_sold'.tr,
                          value: controller.reportTotalFuelLiters
                              .toStringAsFixed(1),
                          color: AppColors.primaryAccent,
                        ),
                      ),
                    ],
                  ),
                  if (breakdown.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'product_breakdown'.tr,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: breakdown.entries.map((entry) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${_productLabel(entry.key)}: ${Formatters.formatCurrency(entry.value)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  if (shiftController.shiftEnabled.value &&
                      shiftBreakdown.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'shift_breakdown'.tr,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: shiftBreakdown.entries.map((entry) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${entry.key}: ${Formatters.formatCurrency(entry.value)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final ok = await printerController.printSalesReport(
                              periodTitle: _periodTitle(controller),
                              totalRevenue: controller.reportTotalRevenue,
                              receiptCount: controller.reportSales.length,
                              totalFuelLiters: controller.reportTotalFuelLiters,
                              productBreakdown: breakdown.map(
                                (k, v) => MapEntry(
                                  AppConstants.findMainProduct(k)
                                          ?.fallbackLabel ??
                                      k.toUpperCase(),
                                  v,
                                ),
                              ),
                              shiftBreakdown: shiftBreakdown,
                            );
                            if (!context.mounted) return;
                            AppSnackbar.show(
                              context: context,
                              title: ok
                                  ? 'test_print_sent'.tr
                                  : 'print_failed'.tr,
                              message: ok
                                  ? 'report_sent_pos'.tr
                                  : printerController.statusMessage.value,
                              isError: !ok,
                            );
                          },
                          icon: const Icon(Icons.print_outlined,
                              size: 17, color: Colors.white),
                          label: Text(
                            'print_pos_report'.tr,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.45)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await ReceiptExportService.openSalesReportA4Pdf(
                              stationName: storage.stationName,
                              stationAddress: storage.stationAddress,
                              stationPhone: storage.stationPhone,
                              periodTitle: _periodTitle(controller),
                              totalRevenue: controller.reportTotalRevenue,
                              receiptCount: controller.reportSales.length,
                              totalFuelLiters: controller.reportTotalFuelLiters,
                              productBreakdown: breakdown.map(
                                (k, v) => MapEntry(_productLabel(k), v),
                              ),
                              shiftBreakdown: shiftBreakdown,
                              languageCode: storage.languageCode,
                            );
                          },
                          icon: const Icon(Icons.picture_as_pdf, size: 17),
                          label: Text(
                            'print_normal_report'.tr,
                            style: const TextStyle(fontSize: 12),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryLight,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                hintText: 'search_sales_hint'.tr,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => controller.searchQuery.value = value,
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    Icon(Icons.receipt_long_outlined,
                        size: 64, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text('no_sales_found'.tr),
                  ],
                ),
              )
            else
              ...items.map((sale) {
                final productConfig =
                    AppConstants.findMainProduct(sale.mainItemName);
                final displayProduct = _productLabel(sale.mainItemName);
                final accentColor =
                    productConfig?.cardColor ?? const Color(0xFF0284C7);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: accentColor.withValues(alpha: 0.15),
                      child: Icon(
                        productConfig?.icon ?? Icons.receipt,
                        color: accentColor,
                      ),
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'car_prefix'.trParams({'car': sale.carNo}),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          Formatters.formatCurrency(sale.grandTotal),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: accentColor,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'receipt_item_line'.trParams({
                              'no': sale.receiptNo,
                              'product': displayProduct,
                            }),
                          ),
                          Text(
                            'date_prefix'.trParams({'date': sale.date}),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          if (sale.shiftName != null &&
                              sale.shiftName!.isNotEmpty)
                            Text(
                              sale.cashierName != null &&
                                      sale.cashierName!.isNotEmpty
                                  ? '${sale.shiftName} • ${sale.cashierName}'
                                  : sale.shiftName!,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Get.to(
                        () => ReceiptFormPage(
                          productKey: sale.mainItemName,
                          existingSale: sale,
                        ),
                      );
                    },
                  ),
                );
              }),
          ],
        ),
      );
    });
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primaryDark : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _ReportMetricBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ReportMetricBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
