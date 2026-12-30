import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../weighing/domain/bag_weight_model.dart';
import '../../weighing/domain/session_summary_model.dart';
import '../../weighing/domain/weighing_session_model.dart';

/// Professional receipt generator that renders Khmer script natively using Flutter's
/// HarfBuzz text engine so that all Khmer subscripts (ជើង), vowels, and ligatures
/// render with 100% typographic perfection (គ្មានដាច់ជើង).
class ReceiptGenerator {
  static const double receiptWidth = 576.0; // Standard 80mm POS width (72mm printable at 203 DPI)
  static const double paddingH = 32.0;
  static const double contentWidth = receiptWidth - (paddingH * 2);

  static const List<String> khmerFontFallbacks = [
    'KhmerOSBattambang',
    'KhmerOS',
    'Kantumruy',
    'NotoSansKhmer',
    'sans-serif',
  ];

  /// Generates a high-resolution PNG receipt image with flawless Khmer text shaping.
  /// When [isSummaryOnly] is true, individual bag rows are omitted to produce a compact summary receipt.
  static Future<Uint8List> generateReceiptImage({
    required WeighingSessionModel session,
    required List<BagWeightModel> bags,
    required SessionSummaryModel summary,
    String shopName = 'កត់ត្រាថ្លឹងស្រូវ',
    String? shopPhone,
    bool isSummaryOnly = false,
  }) async {
    return _renderReceiptNative(
      session: session,
      bags: bags,
      summary: summary,
      shopName: shopName,
      shopPhone: shopPhone,
      isSummaryOnly: isSummaryOnly,
    );
  }

  /// Generates a PDF receipt embedding the natively rendered receipt image.
  /// 100% offline, printable on thermal 80mm printers, and viewable in any PDF reader.
  static Future<Uint8List> generateReceiptPdf({
    required WeighingSessionModel session,
    required List<BagWeightModel> bags,
    required SessionSummaryModel summary,
    String shopName = 'កត់ត្រាថ្លឹងស្រូវ',
    String? shopPhone,
    bool isSummaryOnly = false,
  }) async {
    final imageBytes = await generateReceiptImage(
      session: session,
      bags: bags,
      summary: summary,
      shopName: shopName,
      shopPhone: shopPhone,
      isSummaryOnly: isSummaryOnly,
    );

    // Decode image to get dimensions for exact aspect ratio in PDF
    final codec = await ui.instantiateImageCodec(imageBytes);
    final frame = await codec.getNextFrame();
    final imgWidth = frame.image.width.toDouble();
    final imgHeight = frame.image.height.toDouble();

    final pdf = pw.Document();
    final pdfImage = pw.MemoryImage(imageBytes);

    // 80mm roll width in points (80mm * 2.8346 points/mm ≈ 226.77 points)
    final rollWidthPoints = 80.0 * PdfPageFormat.mm;
    final rollHeightPoints = rollWidthPoints * (imgHeight / imgWidth);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(rollWidthPoints, rollHeightPoints, marginAll: 0),
        build: (pw.Context context) {
          return pw.FullPage(
            ignoreMargins: true,
            child: pw.Image(pdfImage, fit: pw.BoxFit.fill),
          );
        },
      ),
    );

    return pdf.save();
  }

  /// Internal renderer using Flutter's native Canvas & TextPainter with HarfBuzz engine
  static Future<Uint8List> _renderReceiptNative({
    required WeighingSessionModel session,
    required List<BagWeightModel> bags,
    required SessionSummaryModel summary,
    required String shopName,
    String? shopPhone,
    bool isSummaryOnly = false,
  }) async {
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(session.date);
    final bool useTwoColumns = bags.length > 20;
    final int bagRowCount = useTwoColumns ? ((bags.length + 1) ~/ 2) : bags.length;

    // 1. Calculate required height
    double estimatedHeight = 36.0; // Top padding

    // Header
    estimatedHeight += 38.0; // Shop name
    if (shopPhone != null && shopPhone.isNotEmpty) {
      estimatedHeight += 26.0; // Phone
    }
    estimatedHeight += 34.0; // Subtitle (បង្កាន់ដៃថ្លឹងស្រូវ)
    estimatedHeight += 20.0; // Divider

    // Metadata (ID, Date, Customer, Rice type)
    estimatedHeight += 30.0; // ID
    estimatedHeight += 30.0; // Date
    estimatedHeight += 30.0; // Customer
    if (session.riceTypeName != null && session.riceTypeName!.isNotEmpty) {
      estimatedHeight += 30.0; // Rice type
    }
    estimatedHeight += 20.0; // Divider

    if (!isSummaryOnly) {
      // Table Header + Bag rows
      estimatedHeight += 32.0;
      estimatedHeight += 12.0; // Divider
      estimatedHeight += (bagRowCount * 28.0);
      estimatedHeight += 20.0; // Divider
    }

    // Summary (Total bags, Gross weight, Deductions, Net weight, Price)
    estimatedHeight += 30.0; // Total bags
    estimatedHeight += 30.0; // Gross weight
    if (summary.deductionKg > 0) {
      estimatedHeight += 30.0; // Deduction
    }
    estimatedHeight += 32.0; // Net weight
    estimatedHeight += 30.0; // Price per kg
    estimatedHeight += 20.0; // Divider

    // Grand Totals (Total amount, Paid, Remaining)
    estimatedHeight += 44.0; // Grand total amount (big)
    if (session.exchangeRateUsd != null && session.exchangeRateUsd! > 0) {
      estimatedHeight += 28.0; // Exchange rate row
    }
    if (summary.amountPaidKhr > 0) {
      estimatedHeight += 30.0; // Paid
    }
    if (summary.remainingBalanceKhr > 0) {
      estimatedHeight += 34.0; // Remaining
    }
    estimatedHeight += 20.0; // Divider

    // Footer
    estimatedHeight += 32.0; // "សូមអរគុណ!"
    estimatedHeight += 40.0; // Bottom padding

    final double totalHeight = estimatedHeight;

    // 2. Setup Canvas
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, receiptWidth, totalHeight));

    // Fill white background
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, receiptWidth, totalHeight), bgPaint);

    double currentY = 36.0;

    // 3. Draw Header
    _drawText(
      canvas: canvas,
      text: shopName,
      y: currentY,
      fontSize: 24,
      isBold: true,
      align: TextAlign.center,
    );
    currentY += 38.0;

    if (shopPhone != null && shopPhone.isNotEmpty) {
      _drawText(
        canvas: canvas,
        text: 'ទូរស័ព្ទ: $shopPhone',
        y: currentY,
        fontSize: 16,
        color: const Color(0xFF4B5563),
        align: TextAlign.center,
      );
      currentY += 26.0;
    }

    _drawText(
      canvas: canvas,
      text: isSummaryOnly ? 'បង្កាន់ដៃថ្លឹងស្រូវ (សង្ខេប)' : 'បង្កាន់ដៃថ្លឹងស្រូវ (ពេញ)',
      y: currentY,
      fontSize: 20,
      isBold: true,
      align: TextAlign.center,
    );
    currentY += 34.0;

    _drawDivider(canvas, currentY, thickness: 1.5);
    currentY += 16.0;

    // 4. Draw Metadata
    _drawRow(canvas, currentY, 'លេខបង្កាន់ដៃ:', '#${session.id.toString().padLeft(5, '0')}', isValueBold: true);
    currentY += 30.0;

    _drawRow(canvas, currentY, 'កាលបរិច្ឆេទ:', dateStr);
    currentY += 30.0;

    _drawRow(canvas, currentY, 'អតិថិជន:', session.customerName ?? 'អតិថិជនទូទៅ', isValueBold: true);
    currentY += 30.0;

    if (session.riceTypeName != null && session.riceTypeName!.isNotEmpty) {
      _drawRow(canvas, currentY, 'ប្រភេទស្រូវ:', session.riceTypeName!, isValueBold: true);
      currentY += 30.0;
    }

    _drawDivider(canvas, currentY, thickness: 1.5);
    currentY += 14.0;

    // 5. Draw Bag Table (only in full receipt mode)
    if (!isSummaryOnly) {
      if (useTwoColumns) {
        // Two columns table header
        final halfWidth = (contentWidth - 20) / 2;
        _drawTableHeader(canvas, currentY, paddingH, halfWidth);
        _drawTableHeader(canvas, currentY, paddingH + halfWidth + 20, halfWidth);
        currentY += 30.0;
        _drawDivider(canvas, currentY, thickness: 1.0);
        currentY += 10.0;

        final int half = (bags.length + 1) ~/ 2;
        for (int i = 0; i < half; i++) {
          final leftBag = bags[i];
          _drawBagItem(canvas, currentY, paddingH, halfWidth, leftBag);

          final int rightIdx = i + half;
          if (rightIdx < bags.length) {
            final rightBag = bags[rightIdx];
            _drawBagItem(canvas, currentY, paddingH + halfWidth + 20, halfWidth, rightBag);
          }
          currentY += 28.0;
        }
      } else {
        // Single column table header
        _drawTableHeader(canvas, currentY, paddingH, contentWidth);
        currentY += 30.0;
        _drawDivider(canvas, currentY, thickness: 1.0);
        currentY += 10.0;

        for (final bag in bags) {
          _drawBagItem(canvas, currentY, paddingH, contentWidth, bag);
          currentY += 28.0;
        }
      }

      _drawDivider(canvas, currentY, thickness: 1.5);
      currentY += 16.0;
    }

    // 6. Draw Summary
    _drawRow(canvas, currentY, 'ចំនួនបាវសរុប:', '${summary.totalBags} បាវ', isValueBold: true);
    currentY += 30.0;

    _drawRow(canvas, currentY, 'ទម្ងន់សរុប:', '${summary.grossWeightKg.toStringAsFixed(1)} kg');
    currentY += 30.0;

    if (summary.deductionKg > 0) {
      _drawRow(canvas, currentY, 'កាត់ទម្ងន់:', '-${summary.deductionKg.toStringAsFixed(1)} kg', valueColor: const Color(0xFFDC2626));
      currentY += 30.0;
    }

    _drawRow(canvas, currentY, 'ទម្ងន់សុទ្ធ:', '${summary.netWeightKg.toStringAsFixed(1)} kg', isLabelBold: true, isValueBold: true, fontSize: 18);
    currentY += 32.0;

    _drawRow(canvas, currentY, 'តម្លៃក្នុង 1 kg:', '${NumberFormat('#,###').format(summary.pricePerKg)} ៛');
    currentY += 30.0;

    _drawDivider(canvas, currentY, thickness: 1.0);
    currentY += 14.0;

    // 7. Draw Grand Totals
    final exchangeRate = session.exchangeRateUsd;
    final totalText = (exchangeRate != null && exchangeRate > 0)
        ? '${NumberFormat('#,###').format(summary.finalAmountKhr)} ៛ (\$${NumberFormat('#,##0.00').format(summary.finalAmountKhr / exchangeRate)})'
        : '${NumberFormat('#,###').format(summary.finalAmountKhr)} ៛';

    _drawRow(
      canvas,
      currentY,
      'ប្រាក់សរុប:',
      totalText,
      fontSize: (exchangeRate != null && exchangeRate > 0) ? 19 : 22,
      isLabelBold: true,
      isValueBold: true,
      valueColor: const Color(0xFF15803D),
    );
    currentY += 40.0;

    if (exchangeRate != null && exchangeRate > 0) {
      _drawRow(
        canvas,
        currentY,
        'អត្រាប្តូរប្រាក់:',
        '1\$ = ${NumberFormat('#,###').format(exchangeRate.round())} ៛',
        fontSize: 14,
      );
      currentY += 28.0;
    }

    if (summary.amountPaidKhr > 0) {
      _drawRow(canvas, currentY, 'ប្រាក់បានបង់:', '${NumberFormat('#,###').format(summary.amountPaidKhr)} ៛');
      currentY += 30.0;
    }

    if (summary.remainingBalanceKhr > 0) {
      _drawRow(
        canvas,
        currentY,
        'ប្រាក់នៅសល់:',
        '${NumberFormat('#,###').format(summary.remainingBalanceKhr)} ៛',
        fontSize: 18,
        isLabelBold: true,
        isValueBold: true,
        valueColor: const Color(0xFFDC2626),
      );
      currentY += 34.0;
    }

    _drawDivider(canvas, currentY, isDashed: true);
    currentY += 18.0;

    // 8. Draw Footer
    _drawText(
      canvas: canvas,
      text: 'សូមអរគុណ! សូមអញ្ជើញមកពិគ្រោះថ្លឹងស្រូវម្តងទៀត',
      y: currentY,
      fontSize: 15,
      color: const Color(0xFF4B5563),
      align: TextAlign.center,
    );

    // 9. Finalize Image
    final picture = recorder.endRecording();
    final image = await picture.toImage(receiptWidth.toInt(), totalHeight.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  // --- Canvas Helper Methods ---

  static void _drawText({
    required Canvas canvas,
    required String text,
    required double y,
    required double fontSize,
    bool isBold = false,
    Color color = const Color(0xFF111827),
    TextAlign align = TextAlign.left,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: khmerFontFallbacks.first,
          fontFamilyFallback: khmerFontFallbacks,
          fontSize: fontSize,
          fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          color: color,
        ),
      ),
      textAlign: align,
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout(maxWidth: contentWidth);

    double x = paddingH;
    if (align == TextAlign.center) {
      x = paddingH + (contentWidth - tp.width) / 2;
    } else if (align == TextAlign.right) {
      x = receiptWidth - paddingH - tp.width;
    }

    tp.paint(canvas, Offset(x, y));
  }

  static void _drawRow(
    Canvas canvas,
    double y,
    String label,
    String value, {
    double fontSize = 16,
    bool isLabelBold = false,
    bool isValueBold = false,
    Color labelColor = const Color(0xFF374151),
    Color valueColor = const Color(0xFF111827),
  }) {
    final leftTp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: khmerFontFallbacks.first,
          fontFamilyFallback: khmerFontFallbacks,
          fontSize: fontSize,
          fontWeight: isLabelBold ? FontWeight.bold : FontWeight.w500,
          color: labelColor,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    leftTp.layout(maxWidth: contentWidth * 0.55);
    leftTp.paint(canvas, Offset(paddingH, y));

    final rightTp = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: khmerFontFallbacks.first,
          fontFamilyFallback: khmerFontFallbacks,
          fontSize: fontSize,
          fontWeight: isValueBold ? FontWeight.bold : FontWeight.w500,
          color: valueColor,
        ),
      ),
      textAlign: TextAlign.right,
      textDirection: ui.TextDirection.ltr,
    );
    rightTp.layout(maxWidth: contentWidth * 0.45);
    rightTp.paint(canvas, Offset(receiptWidth - paddingH - rightTp.width, y));
  }

  static void _drawTableHeader(Canvas canvas, double y, double x, double width) {
    final leftTp = TextPainter(
      text: const TextSpan(
        text: 'ល.រ',
        style: TextStyle(
          fontFamily: 'KhmerOSBattambang',
          fontFamilyFallback: khmerFontFallbacks,
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Color(0xFF111827),
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    leftTp.layout();
    leftTp.paint(canvas, Offset(x + 4, y));

    final rightTp = TextPainter(
      text: const TextSpan(
        text: 'ទម្ងន់ (kg)',
        style: TextStyle(
          fontFamily: 'KhmerOSBattambang',
          fontFamilyFallback: khmerFontFallbacks,
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Color(0xFF111827),
        ),
      ),
      textAlign: TextAlign.right,
      textDirection: ui.TextDirection.ltr,
    );
    rightTp.layout();
    rightTp.paint(canvas, Offset(x + width - rightTp.width - 4, y));
  }

  static void _drawBagItem(Canvas canvas, double y, double x, double width, BagWeightModel bag) {
    final leftTp = TextPainter(
      text: TextSpan(
        text: '#${bag.bagNumber}',
        style: const TextStyle(
          fontFamily: 'KhmerOSBattambang',
          fontFamilyFallback: khmerFontFallbacks,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Color(0xFF4B5563),
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    leftTp.layout();
    leftTp.paint(canvas, Offset(x + 4, y));

    final rightTp = TextPainter(
      text: TextSpan(
        text: '${bag.weightKg.toStringAsFixed(1)} kg',
        style: const TextStyle(
          fontFamily: 'KhmerOSBattambang',
          fontFamilyFallback: khmerFontFallbacks,
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Color(0xFF111827),
        ),
      ),
      textAlign: TextAlign.right,
      textDirection: ui.TextDirection.ltr,
    );
    rightTp.layout();
    rightTp.paint(canvas, Offset(x + width - rightTp.width - 4, y));
  }

  static void _drawDivider(Canvas canvas, double y, {bool isDashed = false, double thickness = 1.0}) {
    final paint = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..strokeWidth = thickness;

    if (!isDashed) {
      canvas.drawLine(const Offset(paddingH, 0) + Offset(0, y), Offset(receiptWidth - paddingH, y), paint);
    } else {
      double startX = paddingH;
      while (startX < receiptWidth - paddingH) {
        canvas.drawLine(Offset(startX, y), Offset(startX + 6, y), paint);
        startX += 10;
      }
    }
  }
}
