import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_colors.dart';
import 'package:flingstation2/core/utils/app_snackbar.dart';
import 'package:flingstation2/core/widgets/dotted_wave_background.dart';
import 'package:flingstation2/core/widgets/gradient_app_bar.dart';
import 'package:flingstation2/features/printer/presentation/controllers/printer_controller.dart';

class PrinterSettingsPage extends StatefulWidget {
  const PrinterSettingsPage({super.key});

  @override
  State<PrinterSettingsPage> createState() => _PrinterSettingsPageState();
}

class _PrinterSettingsPageState extends State<PrinterSettingsPage> {
  final PrinterController _controller = Get.find<PrinterController>();

  @override
  void initState() {
    super.initState();
    _controller.scanPairedDevices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'printer_setup_title'.tr,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'refresh_printers'.tr,
            onPressed: _controller.scanPairedDevices,
          ),
        ],
      ),
      body: DottedWaveBackground(
        child: Obx(() {
          final selected = _controller.selectedPrinter.value;
          final connected = _controller.isConnected.value;
          final filtered = _controller.filteredDevices;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (!_controller.bluetoothEnabled.value) ...[
                Card(
                  color: Colors.orange.shade50,
                  child: ListTile(
                    leading: Icon(Icons.bluetooth_disabled,
                        color: Colors.orange.shade800, size: 28),
                    title: Text(
                      'bluetooth_off_title'.tr,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade900,
                      ),
                    ),
                    subtitle: Text('bluetooth_off_msg'.tr),
                    trailing: TextButton(
                      onPressed: _controller.scanPairedDevices,
                      child: Text('refresh_printers'.tr.split(' ').first),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: (connected
                                    ? Colors.green
                                    : AppColors.primaryAccent)
                                .withValues(alpha: 0.14),
                            child: Icon(
                              connected
                                  ? Icons.bluetooth_connected
                                  : Icons.bluetooth_searching,
                              color: connected
                                  ? Colors.green.shade700
                                  : AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  connected
                                      ? 'connected_printer'.trParams({
                                          'name': selected?.name ?? 'Printer',
                                        })
                                      : 'no_printer_connected'.tr,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (selected != null)
                                  Text(
                                    selected.macAddress,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (connected)
                            OutlinedButton(
                              onPressed: _controller.disconnect,
                              child: Text('disconnect'.tr),
                            ),
                        ],
                      ),
                      if (_controller.statusMessage.value.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          _controller.statusMessage.value,
                          style: TextStyle(
                            color: connected
                                ? Colors.green.shade700
                                : Colors.orange.shade800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      if (_controller.permissionPermanentlyDenied.value) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: _controller.openBluetoothAppSettings,
                          icon: const Icon(Icons.settings_applications),
                          label: Text('open_app_settings'.tr),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _controller.isScanning.value
                                  ? null
                                  : _controller.scanPairedDevices,
                              icon: const Icon(Icons.bluetooth_searching),
                              label: Text(
                                _controller.isScanning.value
                                    ? 'scanning_printers'.tr
                                    : 'scan_printers_btn'.tr,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: connected
                                  ? () async {
                                      final ok =
                                          await _controller.printTestTicket();
                                      if (!context.mounted) return;
                                      AppSnackbar.show(
                                        context: context,
                                        title: ok
                                            ? 'test_print_sent'.tr
                                            : 'print_failed'.tr,
                                        message: ok
                                            ? 'test_print_ok_msg'.tr
                                            : 'test_print_fail_msg'.tr,
                                        isError: !ok,
                                      );
                                    }
                                  : null,
                              icon: const Icon(Icons.print),
                              label: Text('print_test_ticket'.tr),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text('auto_reconnect'.tr),
                      subtitle: Text('auto_reconnect_sub'.tr),
                      value: _controller.autoReconnect.value,
                      onChanged: _controller.setAutoReconnect,
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'paper_width'.tr,
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                          SegmentedButton<int>(
                            segments: const [
                              ButtonSegment(value: 58, label: Text('58 mm')),
                              ButtonSegment(value: 80, label: Text('80 mm')),
                            ],
                            selected: {_controller.paperSizeMm.value},
                            onSelectionChanged: (set) {
                              _controller.setPaperSize(set.first);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'paired_printers'.tr,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_controller.isScanning.value)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              if (_controller.devices.isNotEmpty) ...[
                const SizedBox(height: 8),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'filter_printers_hint'.tr,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (v) => _controller.deviceFilter.value = v,
                ),
              ],
              const SizedBox(height: 10),
              if (filtered.isEmpty && !_controller.isScanning.value)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.print_disabled,
                            size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text(
                          'no_paired_printers'.tr,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filtered.map((device) {
                  final isDeviceConnected =
                      selected?.macAddress == device.macAddress && connected;
                  final isConnectingThis = _controller.isConnecting.value &&
                      _controller.connectingMac.value == device.macAddress;
                  final isPrinter = device.isPrinter;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (isDeviceConnected
                                ? Colors.green
                                : (isPrinter
                                    ? AppColors.primary
                                    : Colors.grey))
                            .withValues(alpha: 0.12),
                        child: Icon(
                          isPrinter ? Icons.print : Icons.bluetooth,
                          color: isDeviceConnected
                              ? Colors.green.shade700
                              : (isPrinter
                                  ? AppColors.primary
                                  : Colors.grey.shade600),
                        ),
                      ),
                      title: Text(
                        device.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isPrinter
                              ? AppColors.textPrimary
                              : Colors.grey.shade700,
                        ),
                      ),
                      subtitle: Text(device.macAddress),
                      trailing: !isPrinter
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'not_a_printer'.tr,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            )
                          : isConnectingThis
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : ElevatedButton(
                                  onPressed: isDeviceConnected
                                      ? null
                                      : () async {
                                          final ok = await _controller
                                              .connectDevice(device);
                                          if (!context.mounted) return;
                                          AppSnackbar.show(
                                            context: context,
                                            title: ok
                                                ? 'connected'.tr
                                                : 'print_failed'.tr,
                                            message:
                                                _controller.statusMessage.value,
                                            isError: !ok,
                                          );
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isDeviceConnected
                                        ? Colors.green
                                        : AppColors.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: Text(
                                    isDeviceConnected
                                        ? 'connected'.tr
                                        : 'connect'.tr,
                                  ),
                                ),
                    ),
                  );
                }),
            ],
          );
        }),
      ),
    );
  }
}
