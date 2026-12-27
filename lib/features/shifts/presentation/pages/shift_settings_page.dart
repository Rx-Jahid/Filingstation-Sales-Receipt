import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_colors.dart';
import 'package:flingstation2/core/utils/app_snackbar.dart';
import 'package:flingstation2/core/widgets/dotted_wave_background.dart';
import 'package:flingstation2/core/widgets/gradient_app_bar.dart';
import 'package:flingstation2/features/shifts/data/models/shift_model.dart';
import 'package:flingstation2/features/shifts/presentation/controllers/shift_controller.dart';

class ShiftSettingsPage extends StatelessWidget {
  const ShiftSettingsPage({super.key});

  Future<void> _openAddCashierDialog(BuildContext context) async {
    final controller = Get.find<ShiftController>();
    await Get.dialog(
      _AddCashierDialog(
        onSave: (name) async {
          await controller.addCashier(name);
          AppSnackbar.show(title: 'added'.tr, message: name.trim());
        },
      ),
    );
  }

  Future<void> _openShiftFormDialog(
    BuildContext context, {
    ShiftModel? existing,
  }) async {
    final controller = Get.find<ShiftController>();
    await Get.dialog(
      _ShiftFormDialog(
        existing: existing,
        cashiers: controller.cashiers.toList(),
        onSave: (name, startTime, endTime, cashierName) async {
          if (existing != null) {
            await controller.updateShift(
              existing.copyWith(
                name: name,
                startTime: startTime,
                endTime: endTime,
                cashierName: cashierName,
              ),
            );
          } else {
            await controller.addShift(
              name: name,
              startTime: startTime,
              endTime: endTime,
              cashierName: cashierName,
            );
          }
          AppSnackbar.show(title: 'saved'.tr, message: name);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ShiftController>();

    return Scaffold(
      appBar: GradientAppBar(title: 'shift_settings_title'.tr),
      body: DottedWaveBackground(
        child: Obx(() {
          final enabled = controller.shiftEnabled.value;
          final shifts = controller.shifts;
          final activeId = controller.activeShiftId.value;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: [
              Card(
                child: SwitchListTile(
                  title: Text(
                    'enable_shifts'.tr,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('enable_shifts_sub'.tr),
                  value: enabled,
                  activeThumbColor: AppColors.primary,
                  onChanged: controller.toggleShiftEnabled,
                ),
              ),
              const SizedBox(height: 12),
              // Dedicated Cashiers Management Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.people_outline,
                                  color: AppColors.primary),
                              const SizedBox(width: 8),
                              Text(
                                'cashiers_section_title'.tr,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: () => _openAddCashierDialog(context),
                            icon: const Icon(Icons.person_add_alt_1, size: 18),
                            label: Text('add_cashier'.tr),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (controller.cashiers.isEmpty)
                        Text(
                          'no_cashiers_added'.tr,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: controller.cashiers.map((cashier) {
                            return InputChip(
                              avatar: const Icon(Icons.person,
                                  size: 16, color: AppColors.primary),
                              label: Text(cashier),
                              onDeleted: () =>
                                  controller.deleteCashier(cashier),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await controller.resetToDefaultShifts();
                        if (!context.mounted) return;
                        AppSnackbar.show(
                          context: context,
                          title: 'saved'.tr,
                          message: 'reset_default_shifts'.tr,
                        );
                      },
                      icon: const Icon(Icons.restart_alt, size: 18),
                      label: Text(
                        'reset_default_shifts'.tr,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: shifts.isEmpty
                          ? null
                          : () async {
                              await controller.clearAllShifts();
                              if (!context.mounted) return;
                              AppSnackbar.show(
                                context: context,
                                title: 'cleanup_complete'.tr,
                                message: 'clear_all_shifts'.tr,
                              );
                            },
                      icon: const Icon(Icons.delete_sweep_outlined,
                          size: 18, color: Colors.red),
                      label: Text(
                        'clear_all_shifts'.tr,
                        style: const TextStyle(color: Colors.red),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (shifts.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.schedule_outlined,
                            size: 54, color: Colors.grey.shade400),
                        const SizedBox(height: 10),
                        Text(
                          'no_shifts_added'.tr,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...shifts.map((shift) {
                  final isActive = enabled && shift.id == activeId;
                  final isClosed = controller.isShiftClosedToday(shift.id);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: (isActive
                                ? AppColors.primary
                                : AppColors.primaryLight)
                            .withValues(alpha: 0.14),
                        child: Icon(
                          isActive ? Icons.play_circle_filled : Icons.schedule,
                          color: isActive
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              shift.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          if (isActive)
                            _ShiftStatusChip(
                              label: 'active_shift_badge'.tr,
                              color: Colors.green.shade700,
                            )
                          else if (isClosed)
                            _ShiftStatusChip(
                              label: 'closed_shift_badge'.tr,
                              color: Colors.grey.shade600,
                            ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(shift.timeRange),
                          if (shift.cashierName.isNotEmpty)
                            Text(
                              'cashier_prefix'
                                  .trParams({'name': shift.cashierName}),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (action) async {
                          if (action == 'activate') {
                            await controller.selectActiveShift(shift.id);
                          } else if (action == 'edit') {
                            if (context.mounted) {
                              await _openShiftFormDialog(context,
                                  existing: shift);
                            }
                          } else if (action == 'delete') {
                            await controller.deleteShift(shift.id);
                          }
                        },
                        itemBuilder: (_) => [
                          if (!isActive)
                            PopupMenuItem(
                              value: 'activate',
                              child: Text('set_active_shift'.tr),
                            ),
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('edit_shift'.tr),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(
                              'delete'.tr,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                      onTap: () =>
                          _openShiftFormDialog(context, existing: shift),
                    ),
                  );
                }),
            ],
          );
        }),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openShiftFormDialog(context),
        icon: const Icon(Icons.add),
        label: Text('add_shift'.tr),
      ),
    );
  }
}

class _ShiftStatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _ShiftStatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _AddCashierDialog extends StatefulWidget {
  final Future<void> Function(String name) onSave;

  const _AddCashierDialog({required this.onSave});

  @override
  State<_AddCashierDialog> createState() => _AddCashierDialogState();
}

class _AddCashierDialogState extends State<_AddCashierDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('add_cashier'.tr),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nameCtrl,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'cashier_name_label'.tr,
            hintText: 'cashier_name_hint'.tr,
            prefixIcon: const Icon(Icons.person_outline),
          ),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'cashier_name_required'.tr
              : null,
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
            final name = _nameCtrl.text.trim();
            Navigator.of(context).pop();
            await widget.onSave(name);
          },
          child: Text('save'.tr),
        ),
      ],
    );
  }
}

class _ShiftFormDialog extends StatefulWidget {
  final ShiftModel? existing;
  final List<String> cashiers;
  final Future<void> Function(
    String name,
    String startTime,
    String endTime,
    String cashierName,
  ) onSave;

  const _ShiftFormDialog({
    required this.existing,
    required this.cashiers,
    required this.onSave,
  });

  @override
  State<_ShiftFormDialog> createState() => _ShiftFormDialogState();
}

class _ShiftFormDialogState extends State<_ShiftFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _startCtrl;
  late final TextEditingController _endCtrl;
  late final TextEditingController _cashierCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _startCtrl =
        TextEditingController(text: widget.existing?.startTime ?? '06:00 AM');
    _endCtrl =
        TextEditingController(text: widget.existing?.endTime ?? '02:00 PM');
    _cashierCtrl =
        TextEditingController(text: widget.existing?.cashierName ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    _cashierCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(TextEditingController target) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && mounted) {
      target.text = picked.format(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing != null ? 'edit_shift'.tr : 'add_shift'.tr),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: 'shift_name_label'.tr,
                  hintText: 'shift_name_hint'.tr,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'shift_name_error'.tr
                    : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startCtrl,
                      readOnly: true,
                      onTap: () => _pickTime(_startCtrl),
                      decoration: InputDecoration(
                        labelText: 'shift_start_label'.tr,
                        suffixIcon: const Icon(Icons.access_time, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _endCtrl,
                      readOnly: true,
                      onTap: () => _pickTime(_endCtrl),
                      decoration: InputDecoration(
                        labelText: 'shift_end_label'.tr,
                        suffixIcon: const Icon(Icons.access_time, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _cashierCtrl,
                decoration: InputDecoration(
                  labelText: 'cashier_name_label'.tr,
                  hintText: 'cashier_name_hint'.tr,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              if (widget.cashiers.isNotEmpty) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: widget.cashiers.map((c) {
                      return ActionChip(
                        avatar: const Icon(Icons.person, size: 15),
                        label: Text(c, style: const TextStyle(fontSize: 12)),
                        onPressed: () {
                          _cashierCtrl.text = c;
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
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
            final name = _nameCtrl.text.trim();
            final start = _startCtrl.text.trim();
            final end = _endCtrl.text.trim();
            final cashier = _cashierCtrl.text.trim();
            Navigator.of(context).pop();
            await widget.onSave(name, start, end, cashier);
          },
          child: Text('save'.tr),
        ),
      ],
    );
  }
}
