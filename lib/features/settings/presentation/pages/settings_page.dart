import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_colors.dart';
import 'package:flingstation2/core/storage/storage_service.dart';
import 'package:flingstation2/core/theme/app_theme.dart';
import 'package:flingstation2/core/utils/app_snackbar.dart';
import 'package:flingstation2/features/printer/presentation/controllers/printer_controller.dart';
import 'package:flingstation2/features/printer/presentation/pages/printer_settings_page.dart';
import 'package:flingstation2/features/products/presentation/pages/extra_item_list_page.dart';
import 'package:flingstation2/features/products/presentation/pages/main_product_list_page.dart';
import 'package:flingstation2/features/sales_history/presentation/controllers/sales_history_controller.dart';
import 'package:flingstation2/features/shifts/presentation/controllers/shift_controller.dart';
import 'package:flingstation2/features/shifts/presentation/pages/shift_settings_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final StorageService _storage = Get.find<StorageService>();
  final PrinterController _printerController = Get.find<PrinterController>();

  Future<void> _showStationInfoDialog(BuildContext context) async {
    await Get.dialog(
      _StationInfoDialog(
        stationName: _storage.stationName,
        stationAddress: _storage.stationAddress,
        stationPhone: _storage.stationPhone,
      ),
    );
  }

  Future<void> _confirmDeleteOldData() async {
    final salesController = Get.find<SalesHistoryController>();
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text('delete_old_title'.tr),
        content: Text('delete_old_msg'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('cancel'.tr),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Get.back(result: true),
            child: Text('delete'.tr),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final deletedCount = await salesController.deleteOldSales(days: 30);
      AppSnackbar.show(
        title: 'cleanup_complete'.tr,
        message: 'deleted_records_msg'.trParams({'count': '$deletedCount'}),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
      children: [
        // Header Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppTheme.appBarGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                child: const Icon(
                  Icons.tune,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'settings_header_title'.tr,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'settings_header_sub'.tr,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Section 1: General & Language
        _SectionLabel(title: 'settings_sec_general'.tr),
        Card(
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.translate, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'language_setting'.tr,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'bn',
                          label: Text('language_bangla'.tr),
                        ),
                        ButtonSegment(
                          value: 'en',
                          label: Text('language_english'.tr),
                        ),
                      ],
                      selected: {_storage.languageCode},
                      onSelectionChanged: (set) async {
                        await _storage.setLanguageCode(set.first);
                        setState(() {});
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Separate Receipt Language Setting
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.receipt_long,
                        color: AppColors.primaryLight),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'receipt_language_setting'.tr,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'receipt_language_sub'.tr,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'bn',
                          label: Text('language_bangla'.tr),
                        ),
                        ButtonSegment(
                          value: 'en',
                          label: Text('language_english'.tr),
                        ),
                      ],
                      selected: {_storage.receiptLanguageCode},
                      onSelectionChanged: (set) async {
                        await _storage.setReceiptLanguageCode(set.first);
                        setState(() {});
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Obx(() {
                final shiftController = Get.find<ShiftController>();
                final active = shiftController.activeShift;
                return _SettingsListRow(
                  icon: Icons.schedule_rounded,
                  iconColor: AppColors.primary,
                  title: 'shift_settings_title'.tr,
                  subtitle: active != null
                      ? '${active.name} (${active.timeRange})'
                      : 'shift_settings_sub'.tr,
                  onTap: () => Get.to(() => const ShiftSettingsPage()),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Section 2: Printer & Receipt
        _SectionLabel(title: 'settings_sec_printer'.tr),
        Card(
          child: Column(
            children: [
              Obx(() {
                final connected = _printerController.isConnected.value;
                return _SettingsListRow(
                  icon: Icons.print,
                  iconColor:
                      connected ? AppColors.primary : AppColors.primaryAccent,
                  title: 'bluetooth_printer'.tr,
                  subtitle: connected ? 'connected'.tr : 'tap_to_setup'.tr,
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (connected ? Colors.green : Colors.orange)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      connected ? 'connected'.tr : 'tap_to_setup'.tr,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: connected
                            ? Colors.green.shade700
                            : Colors.orange.shade800,
                      ),
                    ),
                  ),
                  onTap: () => Get.to(() => const PrinterSettingsPage()),
                );
              }),
              const Divider(height: 1),
              _SettingsListRow(
                icon: Icons.store_outlined,
                iconColor: AppColors.primaryBlue,
                title: 'station_info'.tr,
                subtitle: 'station_info_sub'.tr,
                onTap: () => _showStationInfoDialog(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Section 3: Products & Rates
        _SectionLabel(title: 'settings_sec_products'.tr),
        Card(
          child: Column(
            children: [
              _SettingsListRow(
                icon: Icons.local_gas_station,
                iconColor: AppColors.primaryDark,
                title: 'main_products'.tr,
                subtitle: 'main_products_sub'.tr,
                onTap: () => Get.to(() => const MainProductListPage()),
              ),
              const Divider(height: 1),
              _SettingsListRow(
                icon: Icons.oil_barrel_outlined,
                iconColor: AppColors.primaryLight,
                title: 'extra_products'.tr,
                subtitle: 'extra_products_sub'.tr,
                onTap: () => Get.to(() => const ExtraItemListPage()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Section 4: Data Management
        _SectionLabel(title: 'settings_sec_data'.tr),
        Card(
          child: _SettingsListRow(
            icon: Icons.delete_sweep_outlined,
            iconColor: Colors.redAccent,
            title: 'clear_old_data'.tr,
            subtitle: 'clear_old_data_sub'.tr,
            onTap: _confirmDeleteOldData,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _SettingsListRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsListRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: iconColor.withValues(alpha: 0.12),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _StationInfoDialog extends StatefulWidget {
  final String stationName;
  final String stationAddress;
  final String stationPhone;

  const _StationInfoDialog({
    required this.stationName,
    required this.stationAddress,
    required this.stationPhone,
  });

  @override
  State<_StationInfoDialog> createState() => _StationInfoDialogState();
}

class _StationInfoDialogState extends State<_StationInfoDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.stationName);
    _addressController = TextEditingController(text: widget.stationAddress);
    _phoneController = TextEditingController(text: widget.stationPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('station_details_title'.tr),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              enabled: false,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'station_name_label'.tr,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _addressController,
              enabled: false,
              readOnly: true,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'station_address_label'.tr,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              enabled: false,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'station_phone_label'.tr,
              ),
            ),
          ],
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('close_btn'.tr),
        ),
      ],
    );
  }
}
