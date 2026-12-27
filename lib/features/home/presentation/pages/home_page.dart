import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_colors.dart';
import 'package:flingstation2/core/constants/app_constants.dart';
import 'package:flingstation2/core/theme/app_theme.dart';
import 'package:flingstation2/core/utils/app_snackbar.dart';
import 'package:flingstation2/core/utils/formatters.dart';
import 'package:flingstation2/features/products/presentation/controllers/main_product_controller.dart';
import 'package:flingstation2/features/receipt/presentation/pages/receipt_form_page.dart';
import 'package:flingstation2/features/sales_history/presentation/controllers/sales_history_controller.dart';
import 'package:flingstation2/features/shifts/presentation/controllers/shift_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _showSwitchShiftDialog(
    BuildContext context,
    ShiftController shiftController,
  ) async {
    await Get.dialog(
      AlertDialog(
        title: Text('switch_shift'.tr),
        content: SizedBox(
          width: 340,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...shiftController.shifts.map((s) {
                  final isSelected =
                      s.id == shiftController.activeShiftId.value;
                  return ListTile(
                    leading: Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      s.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      s.cashierName.isNotEmpty
                          ? '${s.timeRange} • ${s.cashierName}'
                          : s.timeRange,
                    ),
                    onTap: () async {
                      await shiftController.selectActiveShift(s.id);
                      Get.back();
                    },
                  );
                }),
                if (shiftController.cashiers.isNotEmpty &&
                    shiftController.activeShift != null) ...[
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'select_cashier'.tr,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: shiftController.cashiers.map((c) {
                      final active = shiftController.activeShift!;
                      final isAssigned = active.cashierName == c;
                      return ChoiceChip(
                        label: Text(c),
                        selected: isAssigned,
                        onSelected: (_) async {
                          await shiftController.assignCashierToShift(
                              active.id, c);
                          Get.back();
                        },
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmCloseShift(
    BuildContext context,
    ShiftController shiftController,
    SalesHistoryController salesController,
  ) async {
    final active = shiftController.activeShift;
    if (active == null) return;
    final shiftTotal = salesController.todayShiftRevenue(active.id);
    final shiftCount = salesController.todayShiftCount(active.id);

    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text('close_shift_title'.tr),
        content: Text(
          'close_shift_msg'.trParams({
            'name': active.name,
            'total': Formatters.formatCurrency(shiftTotal),
            'count': '$shiftCount',
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('cancel'.tr),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: Text('close_shift'.tr),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final closed = await shiftController.closeActiveShift(
        totalRevenue: shiftTotal,
        receiptCount: shiftCount,
      );
      if (closed != null && context.mounted) {
        AppSnackbar.show(
          context: context,
          title: 'shift_closed_title'.tr,
          message: 'shift_closed_msg'.trParams({
            'name': closed.name,
            'total': Formatters.formatCurrency(shiftTotal),
          }),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mainProductController = Get.find<MainProductController>();
    final salesController = Get.find<SalesHistoryController>();
    final shiftController = Get.find<ShiftController>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
      children: [
        // Dark Slate Energy POS Hero Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppTheme.appBarGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 52,
                    width: 52,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Image.asset(
                      'lib/assets/images/gas-station.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'home_welcome'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'home_select_product'.tr,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Obx(() {
                final todayTotal = salesController.todayRevenue;
                final todayCount = salesController.todayCount;
                final activeShift = shiftController.activeShift;
                final shiftTotal = activeShift != null
                    ? salesController.todayShiftRevenue(activeShift.id)
                    : 0.0;
                final shiftCount = activeShift != null
                    ? salesController.todayShiftCount(activeShift.id)
                    : 0;
                final shiftOwnerLabel = activeShift == null
                    ? null
                    : (activeShift.cashierName.isNotEmpty
                        ? activeShift.cashierName
                        : activeShift.name);

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _HeroStatPill(
                            label: 'today_sales'.tr,
                            value: Formatters.formatCurrency(todayTotal),
                            subValue: shiftOwnerLabel != null
                                ? '$shiftOwnerLabel: ${Formatters.formatCurrency(shiftTotal)}'
                                : null,
                            icon: Icons.payments_outlined,
                            accent: AppColors.cream,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _HeroStatPill(
                            label: 'today_receipts'.tr,
                            value: '$todayCount',
                            subValue: shiftOwnerLabel != null
                                ? '$shiftOwnerLabel: $shiftCount'
                                : null,
                            icon: Icons.receipt_long_outlined,
                            accent: AppColors.goldAccent,
                          ),
                        ),
                      ],
                    ),
                    if (activeShift != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _showSwitchShiftDialog(
                                    context, shiftController),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.schedule,
                                      color: AppColors.goldAccent,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        activeShift.cashierName.isNotEmpty
                                            ? '${activeShift.name} • ${activeShift.cashierName}'
                                            : activeShift.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_drop_down,
                                      color: Colors.white70,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => _confirmCloseShift(
                                context,
                                shiftController,
                                salesController,
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.18),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'close_shift'.tr,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // 2-Column Fuel Nozzle Grid
        GridView.builder(
          // padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.08,
          ),
          itemCount: AppConstants.mainProducts.length,
          itemBuilder: (context, index) {
            final product = AppConstants.mainProducts[index];

            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Get.to(
                () => ReceiptFormPage(productKey: product.key),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [product.cardColor, product.accentColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: product.cardColor.withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Center(
                          child: Icon(
                            product.icon,
                            size: 96,
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Align(
                              alignment: Alignment.topRight,
                              child: Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white70,
                                size: 16,
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.24),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Obx(() {
                                    final rate = mainProductController
                                        .getPrice(product.key);
                                    return Text(
                                      '${Formatters.formatCurrency(rate)} / ${product.unit}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 50),
        // Full-width Others / Lubricants Card
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Get.to(
            () => const ReceiptFormPage(
              productKey: AppConstants.othersKey,
            ),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              gradient: AppColors.actionGradient,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'product_others'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'product_others_sub'.tr,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white70,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  final String label;
  final String value;
  final String? subValue;
  final IconData icon;
  final Color accent;

  const _HeroStatPill({
    required this.label,
    required this.value,
    this.subValue,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 19),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 10.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: accent,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (subValue != null)
                  Text(
                    subValue!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
