import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flingstation2/core/localization/receipt_localizer.dart';
import 'package:flingstation2/features/printer/presentation/controllers/printer_controller.dart';

class ReceiptExportData {
  final String stationName;
  final String stationAddress;
  final String stationPhone;
  final String date;
  final String receiptNo;
  final String carNo;
  final String productKey;
  final String mainItemLabel;
  final double mainItemQty;
  final double mainItemRate;
  final double mainItemTotal;
  final bool hasMainItem;
  final List<ReceiptExtraLine> extraLines;
  final double grandTotal;
  final int paperSizeMm;
  final String receiptLanguage;

  const ReceiptExportData({
    required this.stationName,
    required this.stationAddress,
    required this.stationPhone,
    required this.date,
    required this.receiptNo,
    required this.carNo,
    required this.productKey,
    required this.mainItemLabel,
    required this.mainItemQty,
    required this.mainItemRate,
    required this.mainItemTotal,
    required this.hasMainItem,
    required this.extraLines,
    required this.grandTotal,
    this.paperSizeMm = 80,
    this.receiptLanguage = 'bn',
  });
}

class ReceiptExportService {
  ReceiptExportService._();

  static Future<Uint8List> buildPosReceiptPdf(ReceiptExportData data) async {
    final doc = pw.Document();
    final pageFormat =
        data.paperSizeMm == 58 ? PdfPageFormat.roll57 : PdfPageFormat.roll80;
    final lang = data.receiptLanguage;

    if (lang == 'bn') {
      final pngBytes = await _renderBanglaPosReceiptPng(data);
      doc.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: const pw.EdgeInsets.all(4),
          build: (_) => pw.Image(
            pw.MemoryImage(pngBytes),
            fit: pw.BoxFit.fitWidth,
          ),
        ),
      );
      return doc.save();
    }

    final baseFont = pw.Font.courier();
    final boldFont = pw.Font.courierBold();

    final baseStyle = pw.TextStyle(font: baseFont, fontSize: 9);
    final boldStyle = pw.TextStyle(font: boldFont, fontSize: 9);
    final headerStyle = pw.TextStyle(font: boldFont, fontSize: 12);
    final totalStyle = pw.TextStyle(font: boldFont, fontSize: 11);

    String t(String key) => ReceiptLocalizer.tr(key, lang);

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                data.stationName,
                textAlign: pw.TextAlign.center,
                style: headerStyle,
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                data.stationAddress,
                textAlign: pw.TextAlign.center,
                style: baseStyle,
              ),
              pw.Text(
                '${t('mobile')}: ${data.stationPhone}',
                textAlign: pw.TextAlign.center,
                style: baseStyle,
              ),
              pw.Divider(thickness: 0.8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    '${t('r_no')}: ${data.receiptNo}',
                    style: boldStyle,
                  ),
                  pw.Text('${t('date')}: ${data.date}', style: baseStyle),
                ],
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                '${t('car_no')}: ${data.carNo}',
                style: boldStyle,
              ),
              pw.Divider(thickness: 0.8),
              if (data.hasMainItem && data.mainItemTotal > 0) ...[
                _pdfTableRow(
                  [t('product'), t('qty'), t('rate'), t('total')],
                  boldStyle,
                ),
                pw.Divider(borderStyle: pw.BorderStyle.dashed, thickness: 0.5),
                _pdfTableRow(
                  [
                    ReceiptLocalizer.productLabel(data.productKey, lang),
                    data.mainItemQty.toStringAsFixed(2),
                    data.mainItemRate.toStringAsFixed(0),
                    data.mainItemTotal.toStringAsFixed(2),
                  ],
                  boldStyle,
                ),
                pw.Divider(thickness: 0.8),
              ],
              if (data.extraLines.isNotEmpty) ...[
                _pdfTableRow(
                  [t('extra_item'), t('qty'), t('price'), t('total')],
                  boldStyle,
                ),
                pw.Divider(borderStyle: pw.BorderStyle.dashed, thickness: 0.5),
                ...data.extraLines.map(
                  (line) => pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
                    child: _pdfTableRow(
                      [
                        line.name,
                        '${line.quantity}',
                        line.unitPrice.toStringAsFixed(0),
                        line.total.toStringAsFixed(2),
                      ],
                      baseStyle,
                    ),
                  ),
                ),
                pw.Divider(thickness: 0.8),
              ],
              pw.SizedBox(height: 2),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(t('grand_total'), style: totalStyle),
                  pw.Text(
                    '${data.grandTotal.toStringAsFixed(2)} ${t('tk')}',
                    style: totalStyle,
                  ),
                ],
              ),
              pw.Divider(thickness: 1.2),
              pw.SizedBox(height: 4),
              pw.Text(
                t('thank_you'),
                textAlign: pw.TextAlign.center,
                style: boldStyle,
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _pdfTableRow(List<String> cells, pw.TextStyle style) {
    return pw.Row(
      children: [
        pw.Expanded(flex: 5, child: pw.Text(cells[0], style: style)),
        pw.Expanded(
          flex: 2,
          child: pw.Text(cells[1], style: style, textAlign: pw.TextAlign.center),
        ),
        pw.Expanded(
          flex: 2,
          child: pw.Text(cells[2], style: style, textAlign: pw.TextAlign.center),
        ),
        pw.Expanded(
          flex: 3,
          child: pw.Text(cells[3], style: style, textAlign: pw.TextAlign.right),
        ),
      ],
    );
  }

  static Future<void> openPdfPreviewAndSave(ReceiptExportData data) async {
    final pdfBytes = await buildPosReceiptPdf(data);
    await Printing.layoutPdf(
      name: 'receipt_${data.receiptNo}.pdf',
      onLayout: (_) async => pdfBytes,
    );
  }

  static Future<Uint8List> buildSalesReportA4Pdf({
    required String stationName,
    required String stationAddress,
    required String stationPhone,
    required String periodTitle,
    required double totalRevenue,
    required int receiptCount,
    required double totalFuelLiters,
    required Map<String, double> productBreakdown,
    required Map<String, double> shiftBreakdown,
    required String languageCode,
  }) async {
    final doc = pw.Document();

    if (languageCode == 'bn') {
      final pngBytes = await _renderBanglaA4ReportPng(
        stationName: stationName,
        stationAddress: stationAddress,
        stationPhone: stationPhone,
        periodTitle: periodTitle,
        totalRevenue: totalRevenue,
        receiptCount: receiptCount,
        totalFuelLiters: totalFuelLiters,
        productBreakdown: productBreakdown,
        shiftBreakdown: shiftBreakdown,
      );
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(
            pw.MemoryImage(pngBytes),
            fit: pw.BoxFit.contain,
          ),
        ),
      );
      return doc.save();
    }

    final baseFont = pw.Font.helvetica();
    final boldFont = pw.Font.helveticaBold();

    final titleStyle = pw.TextStyle(font: boldFont, fontSize: 18);
    final headingStyle = pw.TextStyle(font: boldFont, fontSize: 13);
    final bodyStyle = pw.TextStyle(font: baseFont, fontSize: 11);
    final boldBody = pw.TextStyle(font: boldFont, fontSize: 11);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(stationName,
                  textAlign: pw.TextAlign.center, style: titleStyle),
              pw.SizedBox(height: 4),
              pw.Text(stationAddress,
                  textAlign: pw.TextAlign.center, style: bodyStyle),
              pw.Text('Mobile: $stationPhone',
                  textAlign: pw.TextAlign.center, style: bodyStyle),
              pw.Divider(thickness: 1.5),
              pw.SizedBox(height: 8),
              pw.Text(
                'Sales Report: $periodTitle',
                style: headingStyle,
              ),
              pw.SizedBox(height: 12),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Total Sales', style: bodyStyle),
                        pw.Text(
                          '${totalRevenue.toStringAsFixed(2)} TK',
                          style: headingStyle,
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Total Receipts', style: bodyStyle),
                        pw.Text('$receiptCount', style: headingStyle),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Fuel Sold (Ltr)', style: bodyStyle),
                        pw.Text(totalFuelLiters.toStringAsFixed(2),
                            style: headingStyle),
                      ],
                    ),
                  ],
                ),
              ),
              if (productBreakdown.isNotEmpty) ...[
                pw.SizedBox(height: 18),
                pw.Text('Product Breakdown', style: headingStyle),
                pw.SizedBox(height: 6),
                ...productBreakdown.entries.map(
                  (e) => pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        vertical: 6, horizontal: 8),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(color: PdfColors.grey300),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(e.key, style: bodyStyle),
                        pw.Text(
                          '${e.value.toStringAsFixed(2)} TK',
                          style: boldBody,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (shiftBreakdown.isNotEmpty) ...[
                pw.SizedBox(height: 18),
                pw.Text('Shift Breakdown', style: headingStyle),
                pw.SizedBox(height: 6),
                ...shiftBreakdown.entries.map(
                  (e) => pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        vertical: 6, horizontal: 8),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(color: PdfColors.grey300),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(e.key, style: bodyStyle),
                        pw.Text(
                          '${e.value.toStringAsFixed(2)} TK',
                          style: boldBody,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  /// Renders Bangla A4 Sales Report using Flutter's native HarfBuzz text shaper
  /// so Bengali conjuncts and vowel signs render cleanly without missing glyphs.
  static Future<Uint8List> _renderBanglaA4ReportPng({
    required String stationName,
    required String stationAddress,
    required String stationPhone,
    required String periodTitle,
    required double totalRevenue,
    required int receiptCount,
    required double totalFuelLiters,
    required Map<String, double> productBreakdown,
    required Map<String, double> shiftBreakdown,
  }) async {
    const double width = 1190; // 2x A4 width (595 * 2)
    const double height = 1684; // 2x A4 height (842 * 2)
    const double pad = 72;
    const double contentWidth = width - pad * 2;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()..color = Colors.white,
    );

    double y = pad;

    double drawText(
      String text, {
      required double x,
      required double yPos,
      required double maxWidth,
      double fontSize = 24,
      FontWeight weight = FontWeight.normal,
      Color color = Colors.black87,
      TextAlign align = TextAlign.left,
    }) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: weight,
            color: color,
            height: 1.35,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
        textAlign: align,
      )..layout(minWidth: maxWidth, maxWidth: maxWidth);
      tp.paint(canvas, Offset(x, yPos));
      return tp.height;
    }

    y += drawText(
      stationName,
      x: pad,
      yPos: y,
      maxWidth: contentWidth,
      fontSize: 38,
      weight: FontWeight.bold,
      color: const Color(0xFF240B36),
      align: TextAlign.center,
    );
    y += 6;
    y += drawText(
      stationAddress,
      x: pad,
      yPos: y,
      maxWidth: contentWidth,
      fontSize: 22,
      align: TextAlign.center,
    );
    y += drawText(
      'মোবাইল: $stationPhone',
      x: pad,
      yPos: y,
      maxWidth: contentWidth,
      fontSize: 22,
      align: TextAlign.center,
    );
    y += 18;
    canvas.drawLine(
      Offset(pad, y),
      Offset(width - pad, y),
      Paint()
        ..color = Colors.black54
        ..strokeWidth = 2.5,
    );
    y += 22;

    y += drawText(
      'বিক্রয় রিপোর্ট: $periodTitle',
      x: pad,
      yPos: y,
      maxWidth: contentWidth,
      fontSize: 28,
      weight: FontWeight.bold,
      color: const Color(0xFF6C1D5F),
    );
    y += 18;

    // Summary Box
    const double boxHeight = 128;
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pad, y, contentWidth, boxHeight),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      boxRect,
      Paint()..color = const Color(0xFFFCF6F8),
    );
    canvas.drawRRect(
      boxRect,
      Paint()
        ..color = const Color(0xFFD5B0C4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    const colW = contentWidth / 3;
    drawText(
      'মোট বিক্রয়',
      x: pad + 20,
      yPos: y + 22,
      maxWidth: colW - 24,
      fontSize: 21,
      color: Colors.black54,
    );
    drawText(
      '${totalRevenue.toStringAsFixed(2)} টাকা',
      x: pad + 20,
      yPos: y + 58,
      maxWidth: colW - 24,
      fontSize: 27,
      weight: FontWeight.bold,
      color: const Color(0xFF240B36),
    );

    drawText(
      'মোট রিসিট',
      x: pad + colW + 20,
      yPos: y + 22,
      maxWidth: colW - 24,
      fontSize: 21,
      color: Colors.black54,
    );
    drawText(
      '$receiptCount টি',
      x: pad + colW + 20,
      yPos: y + 58,
      maxWidth: colW - 24,
      fontSize: 27,
      weight: FontWeight.bold,
      color: const Color(0xFF240B36),
    );

    drawText(
      'মোট তেল (লিটার)',
      x: pad + colW * 2 + 20,
      yPos: y + 22,
      maxWidth: colW - 24,
      fontSize: 21,
      color: Colors.black54,
    );
    drawText(
      totalFuelLiters.toStringAsFixed(2),
      x: pad + colW * 2 + 20,
      yPos: y + 58,
      maxWidth: colW - 24,
      fontSize: 27,
      weight: FontWeight.bold,
      color: const Color(0xFF240B36),
    );

    y += boxHeight + 36;

    double drawBreakdownSection(String title, Map<String, double> entries) {
      var curY = y;
      curY += drawText(
        title,
        x: pad,
        yPos: curY,
        maxWidth: contentWidth,
        fontSize: 26,
        weight: FontWeight.bold,
        color: const Color(0xFF240B36),
      );
      curY += 12;
      for (final e in entries.entries) {
        final rowH = drawText(
          e.key,
          x: pad + 12,
          yPos: curY + 10,
          maxWidth: contentWidth * 0.6,
          fontSize: 22,
        );
        drawText(
          '${e.value.toStringAsFixed(2)} টাকা',
          x: pad + contentWidth * 0.6,
          yPos: curY + 10,
          maxWidth: contentWidth * 0.4 - 12,
          fontSize: 22,
          weight: FontWeight.bold,
          align: TextAlign.right,
        );
        curY += rowH + 20;
        canvas.drawLine(
          Offset(pad, curY),
          Offset(width - pad, curY),
          Paint()
            ..color = Colors.black12
            ..strokeWidth = 1.5,
        );
      }
      return curY + 28;
    }

    if (productBreakdown.isNotEmpty) {
      y = drawBreakdownSection('প্রোডাক্ট ভিত্তিক বিক্রয়', productBreakdown);
    }
    if (shiftBreakdown.isNotEmpty) {
      y = drawBreakdownSection('শিফট ভিত্তিক বিক্রয়', shiftBreakdown);
    }

    final picture = recorder.endRecording();
    final img = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  /// Renders Bangla POS receipt onto a high-DPI canvas image for PDF embedding.
  static Future<Uint8List> _renderBanglaPosReceiptPng(
    ReceiptExportData data,
  ) async {
    final double width = data.paperSizeMm == 58 ? 420 : 560;
    const double pad = 20;
    final double contentWidth = width - pad * 2;
    const double maxHeight = 1800;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width, maxHeight));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, maxHeight),
      Paint()..color = Colors.white,
    );

    double y = pad;
    const lang = 'bn';
    String t(String key) => ReceiptLocalizer.tr(key, lang);

    double drawText(
      String text, {
      required double x,
      required double yPos,
      required double maxWidth,
      double fontSize = 20,
      FontWeight weight = FontWeight.normal,
      TextAlign align = TextAlign.left,
    }) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: weight,
            color: Colors.black,
            height: 1.3,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
        textAlign: align,
      )..layout(minWidth: maxWidth, maxWidth: maxWidth);
      tp.paint(canvas, Offset(x, yPos));
      return tp.height;
    }

    y += drawText(
      data.stationName,
      x: pad,
      yPos: y,
      maxWidth: contentWidth,
      fontSize: 26,
      weight: FontWeight.bold,
      align: TextAlign.center,
    );
    y += 4;
    y += drawText(
      data.stationAddress,
      x: pad,
      yPos: y,
      maxWidth: contentWidth,
      fontSize: 18,
      align: TextAlign.center,
    );
    y += drawText(
      '${t('mobile')}: ${data.stationPhone}',
      x: pad,
      yPos: y,
      maxWidth: contentWidth,
      fontSize: 18,
      align: TextAlign.center,
    );
    y += 10;
    canvas.drawLine(
      Offset(pad, y),
      Offset(width - pad, y),
      Paint()
        ..color = Colors.black87
        ..strokeWidth = 2,
    );
    y += 10;

    final hMeta = drawText(
      '${t('r_no')}: ${data.receiptNo}',
      x: pad,
      yPos: y,
      maxWidth: contentWidth * 0.5,
      fontSize: 19,
      weight: FontWeight.bold,
    );
    drawText(
      '${t('date')}: ${data.date}',
      x: pad + contentWidth * 0.5,
      yPos: y,
      maxWidth: contentWidth * 0.5,
      fontSize: 18,
      align: TextAlign.right,
    );
    y += hMeta + 4;
    y += drawText(
      '${t('car_no')}: ${data.carNo}',
      x: pad,
      yPos: y,
      maxWidth: contentWidth,
      fontSize: 19,
      weight: FontWeight.bold,
    );
    y += 10;
    canvas.drawLine(
      Offset(pad, y),
      Offset(width - pad, y),
      Paint()
        ..color = Colors.black87
        ..strokeWidth = 2,
    );
    y += 10;

    double drawRow(List<String> cells, {bool bold = false}) {
      final w0 = contentWidth * 0.42;
      final w1 = contentWidth * 0.16;
      final w2 = contentWidth * 0.18;
      final w3 = contentWidth * 0.24;
      final weight = bold ? FontWeight.bold : FontWeight.normal;
      final h = drawText(cells[0],
          x: pad, yPos: y, maxWidth: w0, fontSize: 18, weight: weight);
      drawText(cells[1],
          x: pad + w0,
          yPos: y,
          maxWidth: w1,
          fontSize: 18,
          weight: weight,
          align: TextAlign.center);
      drawText(cells[2],
          x: pad + w0 + w1,
          yPos: y,
          maxWidth: w2,
          fontSize: 18,
          weight: weight,
          align: TextAlign.center);
      drawText(cells[3],
          x: pad + w0 + w1 + w2,
          yPos: y,
          maxWidth: w3,
          fontSize: 18,
          weight: weight,
          align: TextAlign.right);
      return h + 6;
    }

    if (data.hasMainItem && data.mainItemTotal > 0) {
      y += drawRow([t('product'), t('qty'), t('rate'), t('total')], bold: true);
      y += drawRow([
        ReceiptLocalizer.productLabel(data.productKey, lang),
        data.mainItemQty.toStringAsFixed(2),
        data.mainItemRate.toStringAsFixed(0),
        data.mainItemTotal.toStringAsFixed(2),
      ], bold: true);
      y += 6;
      canvas.drawLine(
        Offset(pad, y),
        Offset(width - pad, y),
        Paint()
          ..color = Colors.black54
          ..strokeWidth = 1.5,
      );
      y += 10;
    }

    if (data.extraLines.isNotEmpty) {
      y += drawRow(
          [t('extra_item'), t('qty'), t('price'), t('total')],
          bold: true);
      for (final line in data.extraLines) {
        y += drawRow([
          line.name,
          '${line.quantity}',
          line.unitPrice.toStringAsFixed(0),
          line.total.toStringAsFixed(2),
        ]);
      }
      y += 6;
      canvas.drawLine(
        Offset(pad, y),
        Offset(width - pad, y),
        Paint()
          ..color = Colors.black54
          ..strokeWidth = 1.5,
      );
      y += 10;
    }

    final gtH = drawText(
      t('grand_total'),
      x: pad,
      yPos: y,
      maxWidth: contentWidth * 0.5,
      fontSize: 24,
      weight: FontWeight.bold,
    );
    drawText(
      '${data.grandTotal.toStringAsFixed(2)} ${t('tk')}',
      x: pad + contentWidth * 0.5,
      yPos: y,
      maxWidth: contentWidth * 0.5,
      fontSize: 24,
      weight: FontWeight.bold,
      align: TextAlign.right,
    );
    y += gtH + 12;
    canvas.drawLine(
      Offset(pad, y),
      Offset(width - pad, y),
      Paint()
        ..color = Colors.black
        ..strokeWidth = 3,
    );
    y += 14;
    y += drawText(
      t('thank_you'),
      x: pad,
      yPos: y,
      maxWidth: contentWidth,
      fontSize: 20,
      weight: FontWeight.bold,
      align: TextAlign.center,
    );
    y += pad;

    final picture = recorder.endRecording();
    final img = await picture.toImage(width.toInt(), y.ceil());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  static Future<void> openSalesReportA4Pdf({
    required String stationName,
    required String stationAddress,
    required String stationPhone,
    required String periodTitle,
    required double totalRevenue,
    required int receiptCount,
    required double totalFuelLiters,
    required Map<String, double> productBreakdown,
    required Map<String, double> shiftBreakdown,
    required String languageCode,
  }) async {
    final pdfBytes = await buildSalesReportA4Pdf(
      stationName: stationName,
      stationAddress: stationAddress,
      stationPhone: stationPhone,
      periodTitle: periodTitle,
      totalRevenue: totalRevenue,
      receiptCount: receiptCount,
      totalFuelLiters: totalFuelLiters,
      productBreakdown: productBreakdown,
      shiftBreakdown: shiftBreakdown,
      languageCode: languageCode,
    );
    await Printing.layoutPdf(
      name: 'sales_report.pdf',
      onLayout: (_) async => pdfBytes,
    );
  }

  static Future<String> saveReceiptWidgetAsPng(
    GlobalKey boundaryKey,
    String receiptNo,
  ) async {
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('Receipt preview is not ready yet.');
    }

    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Could not encode receipt image.');
    }

    final dir = await _resolveExportDirectory();
    final filePath = p.join(dir.path, 'receipt_$receiptNo.png');
    final file = File(filePath);
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return filePath;
  }

  static Future<Directory> _resolveExportDirectory() async {
    if (Platform.isAndroid) {
      final external = await getExternalStorageDirectory();
      if (external != null) return external;
    }
    final downloads = await getDownloadsDirectory();
    if (downloads != null) return downloads;
    return getApplicationDocumentsDirectory();
  }
}
