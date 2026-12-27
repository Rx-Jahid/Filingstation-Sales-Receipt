import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flingstation2/core/constants/app_colors.dart';
import 'package:flingstation2/core/localization/receipt_localizer.dart';
import 'package:flingstation2/core/theme/app_theme.dart';
import 'package:flingstation2/core/utils/app_snackbar.dart';
import 'package:flingstation2/features/receipt/data/services/receipt_export_service.dart';

class ReceiptPreviewDialog extends StatefulWidget {
  final ReceiptExportData data;
  final Future<bool> Function()? onPrintPos;

  const ReceiptPreviewDialog({
    super.key,
    required this.data,
    this.onPrintPos,
  });

  @override
  State<ReceiptPreviewDialog> createState() => _ReceiptPreviewDialogState();
}

class _ReceiptPreviewDialogState extends State<ReceiptPreviewDialog> {
  final GlobalKey _receiptBoundaryKey = GlobalKey();
  bool _isExporting = false;

  Future<void> _saveImage() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final path = await ReceiptExportService.saveReceiptWidgetAsPng(
        _receiptBoundaryKey,
        widget.data.receiptNo,
      );
      if (!mounted) return;
      AppSnackbar.show(
        context: context,
        title: 'image_saved_title'.tr,
        message: 'image_saved_msg'.trParams({'path': path}),
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.show(
        context: context,
        title: 'pdf_error_title'.tr,
        message: e.toString(),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _savePdf() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      await ReceiptExportService.openPdfPreviewAndSave(widget.data);
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.show(
        context: context,
        title: 'pdf_error_title'.tr,
        message: e.toString(),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final lang = data.receiptLanguage;
    String t(String key) => ReceiptLocalizer.tr(key, lang);
    final paperWidth = data.paperSizeMm == 58 ? 270.0 : 330.0;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                gradient: AppTheme.appBarGradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${'pos_receipt_preview'.tr} (${data.paperSizeMm}mm)',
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
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: RepaintBoundary(
                    key: _receiptBoundaryKey,
                    child: Container(
                      width: paperWidth,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: DefaultTextStyle(
                        style: TextStyle(
                          fontFamily: lang == 'en' ? 'monospace' : null,
                          fontSize: 12,
                          color: Colors.black87,
                          height: 1.35,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              data.stationName,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              data.stationAddress,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11),
                            ),
                            Text(
                              '${t('mobile')}: ${data.stationPhone}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11),
                            ),
                            const _ReceiptDivider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${t('r_no')}: ${data.receiptNo}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                Text('${t('date')}: ${data.date}'),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${t('car_no')}: ${data.carNo}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const _ReceiptDivider(),
                            if (data.hasMainItem && data.mainItemTotal > 0) ...[
                              _ReceiptTableRow(
                                cells: [
                                  t('product'),
                                  t('qty'),
                                  t('rate'),
                                  t('total'),
                                ],
                                bold: true,
                              ),
                              const _ReceiptDivider(dashed: true),
                              _ReceiptTableRow(
                                cells: [
                                  ReceiptLocalizer.productLabel(
                                    data.productKey,
                                    lang,
                                  ),
                                  data.mainItemQty.toStringAsFixed(2),
                                  data.mainItemRate.toStringAsFixed(0),
                                  data.mainItemTotal.toStringAsFixed(2),
                                ],
                                bold: true,
                              ),
                              const _ReceiptDivider(),
                            ],
                            if (data.extraLines.isNotEmpty) ...[
                              _ReceiptTableRow(
                                cells: [
                                  t('extra_item'),
                                  t('qty'),
                                  t('price'),
                                  t('total'),
                                ],
                                bold: true,
                              ),
                              const _ReceiptDivider(dashed: true),
                              ...data.extraLines.map(
                                (line) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: _ReceiptTableRow(
                                    cells: [
                                      line.name,
                                      '${line.quantity}',
                                      line.unitPrice.toStringAsFixed(0),
                                      line.total.toStringAsFixed(2),
                                    ],
                                  ),
                                ),
                              ),
                              const _ReceiptDivider(),
                            ],
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  t('grand_total'),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                Text(
                                  '${data.grandTotal.toStringAsFixed(2)} ${t('tk')}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            const _ReceiptDivider(doubleLine: true),
                            const SizedBox(height: 6),
                            Text(
                              t('thank_you'),
                              textAlign: TextAlign.center,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isExporting ? null : _saveImage,
                          icon: const Icon(Icons.image_outlined, size: 18),
                          label: Text('save_as_image'.tr),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isExporting ? null : _savePdf,
                          icon: const Icon(Icons.picture_as_pdf, size: 18),
                          label: Text('save_as_pdf'.tr),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryDark,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (widget.onPrintPos != null) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isExporting
                            ? null
                            : () async {
                                await widget.onPrintPos!();
                              },
                        icon: const Icon(Icons.print, size: 18),
                        label: Text('print_now'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptTableRow extends StatelessWidget {
  final List<String> cells;
  final bool bold;

  const _ReceiptTableRow({required this.cells, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: 11,
    );
    return Row(
      children: [
        Expanded(flex: 5, child: Text(cells[0], style: style)),
        Expanded(
          flex: 2,
          child: Text(cells[1], style: style, textAlign: TextAlign.center),
        ),
        Expanded(
          flex: 2,
          child: Text(cells[2], style: style, textAlign: TextAlign.center),
        ),
        Expanded(
          flex: 3,
          child: Text(cells[3], style: style, textAlign: TextAlign.right),
        ),
      ],
    );
  }
}

class _ReceiptDivider extends StatelessWidget {
  final bool dashed;
  final bool doubleLine;

  const _ReceiptDivider({this.dashed = false, this.doubleLine = false});

  @override
  Widget build(BuildContext context) {
    if (doubleLine) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          '=' * 34,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: const TextStyle(color: Colors.black54, letterSpacing: 1),
        ),
      );
    }
    if (dashed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          '-' * 34,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: const TextStyle(color: Colors.black45, letterSpacing: 1),
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Divider(height: 1, thickness: 1, color: Colors.black54),
    );
  }
}
