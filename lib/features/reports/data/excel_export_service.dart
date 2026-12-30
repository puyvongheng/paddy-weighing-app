import 'dart:io';
import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../weighing/domain/bag_weight_model.dart';
import '../../weighing/domain/session_summary_model.dart';
import '../../weighing/domain/weighing_session_model.dart';
import 'receipt_generator.dart';

/// Professional Excel (.xlsx) and Image (.png) Export Service for Cambodian Rice Trading
class ExcelExportService {
  /// Generates an Excel (.xlsx) file bytes for a weighing transaction
  static List<int> generateSessionExcel({
    required WeighingSessionModel session,
    required List<BagWeightModel> bags,
    required SessionSummaryModel summary,
  }) {
    final excel = Excel.createExcel();
    final sheetName = 'ប្រតិបត្តិការ_#${session.id}';
    final sheet = excel[sheetName];
    excel.setDefaultSheet(sheetName);
    if (excel.sheets.containsKey('Sheet1')) {
      excel.delete('Sheet1');
    }

    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final timeFormat = DateFormat('HH:mm:ss');

    // Title & Info Header
    sheet.appendRow(
        [TextCellValue('កម្មវិធីកត់ត្រាថ្លឹងស្រូវ (Rice Weight Manager)')]);
    sheet.appendRow([TextCellValue('របាយការណ៍លម្អិតប្រតិបត្តិការថ្លឹងស្រូវ')]);
    sheet.appendRow([TextCellValue('')]);

    // Metadata Rows
    sheet.appendRow([
      TextCellValue('លេខសម្គាល់ប្រតិបត្តិការ:'),
      TextCellValue('#${session.id}')
    ]);
    sheet.appendRow([
      TextCellValue('កាលបរិច្ឆេទ:'),
      TextCellValue(dateFormat.format(session.date))
    ]);
    sheet.appendRow([
      TextCellValue('អតិថិជន:'),
      TextCellValue(session.customerName ?? 'អតិថិជនទូទៅ')
    ]);
    sheet.appendRow([
      TextCellValue('ប្រភេទស្រូវ:'),
      TextCellValue(session.riceTypeName ?? 'មិនបានបញ្ជាក់')
    ]);
    sheet.appendRow([
      TextCellValue('តម្លៃក្នុង ១kg:'),
      TextCellValue('${session.pricePerKg} ៛')
    ]);
    sheet.appendRow([
      TextCellValue('ស្ថានភាព:'),
      TextCellValue(session.status == 'completed' ? 'បានបញ្ចប់' : 'ពង្រាង')
    ]);
    if (session.notes != null && session.notes!.isNotEmpty) {
      sheet.appendRow([TextCellValue('ចំណាំ:'), TextCellValue(session.notes!)]);
    }
    sheet.appendRow([TextCellValue('')]);

    // Bag Table Header
    sheet.appendRow([
      TextCellValue('ល.រ (No.)'),
      TextCellValue('លេខបាវ (Bag #)'),
      TextCellValue('ទម្ងន់គីឡូ (Weight kg)'),
      TextCellValue('ម៉ោងកត់ត្រា (Time)'),
    ]);

    // Data Rows
    for (int i = 0; i < bags.length; i++) {
      final b = bags[i];
      sheet.appendRow([
        IntCellValue(i + 1),
        TextCellValue('#${b.bagNumber}'),
        DoubleCellValue(b.weightKg),
        TextCellValue(timeFormat.format(b.createdAt)),
      ]);
    }

    sheet.appendRow([TextCellValue('')]);

    // Summary Section
    sheet.appendRow([TextCellValue('=== សង្ខេបការគិតប្រាក់ ===')]);
    sheet.appendRow([
      TextCellValue('ចំនួនបាវសរុប:'),
      IntCellValue(summary.totalBags),
      TextCellValue('បាវ')
    ]);
    sheet.appendRow([
      TextCellValue('ទម្ងន់សរុប (Gross):'),
      DoubleCellValue(summary.grossWeightKg),
      TextCellValue('kg')
    ]);
    if (summary.weightDeductionKg > 0) {
      sheet.appendRow([
        TextCellValue('ការកាត់កង:'),
        DoubleCellValue(summary.weightDeductionKg),
        TextCellValue('kg (${session.weightDeductionPercent}%)')
      ]);
      sheet.appendRow([
        TextCellValue('ទម្ងន់សុទ្ធ (Net):'),
        DoubleCellValue(summary.netWeightKg),
        TextCellValue('kg')
      ]);
    }
    sheet.appendRow([
      TextCellValue('តម្លៃក្នុង ១kg:'),
      IntCellValue(session.pricePerKg),
      TextCellValue('៛/kg')
    ]);
    sheet.appendRow([
      TextCellValue('ទឹកប្រាក់សរុប:'),
      IntCellValue(summary.finalAmountKhr),
      TextCellValue('៛')
    ]);
    if (summary.amountPaidKhr > 0) {
      sheet.appendRow([
        TextCellValue('ប្រាក់បានបង់:'),
        IntCellValue(summary.amountPaidKhr),
        TextCellValue('៛')
      ]);
      sheet.appendRow([
        TextCellValue('ប្រាក់នៅសល់:'),
        IntCellValue(summary.remainingKhr),
        TextCellValue('៛')
      ]);
    }

    return excel.encode()!;
  }

  /// Saves the Excel file to storage and Koyframer backup
  static Future<File> saveSessionExcel({
    required WeighingSessionModel session,
    required List<BagWeightModel> bags,
    required SessionSummaryModel summary,
  }) async {
    final bytes = generateSessionExcel(
      session: session,
      bags: bags,
      summary: summary,
    );

    // 1. Save to app documents directory
    final appDir = await getApplicationDocumentsDirectory();
    final fileName =
        'weighing_session_#${session.id}_${DateFormat('yyyyMMdd_HHmmss').format(session.date)}.xlsx';
    final file = File(p.join(appDir.path, fileName));
    await file.writeAsBytes(bytes);

    // 2. Also save to koyframer/exports/ on SDCard/Download for offline security
    try {
      final koyframerDir = Directory('/sdcard/Download/koyframer/exports');
      if (!await koyframerDir.exists()) {
        await koyframerDir.create(recursive: true);
      }
      final backupFile = File(p.join(koyframerDir.path, fileName));
      await backupFile.writeAsBytes(bytes);
    } catch (_) {}

    return file;
  }

  /// Exports and shares the Excel file
  static Future<void> shareSessionExcel({
    required WeighingSessionModel session,
    required List<BagWeightModel> bags,
    required SessionSummaryModel summary,
  }) async {
    final file = await saveSessionExcel(
      session: session,
      bags: bags,
      summary: summary,
    );
    await Share.shareXFiles(
      [XFile(file.path)],
      text:
          'តារាងថ្លឹងស្រូវ #${session.id} (${session.customerName ?? "អតិថិជនទូទៅ"})',
      subject: 'តារាងថ្លឹងស្រូវ #${session.id}',
    );
  }

  static const _mediaChannel = MethodChannel('com.riceweight.rice_weight_manager/media_store');

  /// Saves receipt PNG directly to the phone's Gallery (`Pictures/RiceWeightManager`)
  /// using Android MediaStore (no permission needed on Android 10+).
  static Future<String> saveReceiptToPhoneGallery({
    required WeighingSessionModel session,
    required List<BagWeightModel> bags,
    required SessionSummaryModel summary,
    bool isSummaryOnly = false,
  }) async {
    final pngBytes = await ReceiptGenerator.generateReceiptImage(
      session: session,
      bags: bags,
      summary: summary,
      isSummaryOnly: isSummaryOnly,
    );

    final modeTag = isSummaryOnly ? 'summary' : 'full';
    final fileName =
        'receipt_${modeTag}_#${session.id}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.png';

    // Save into app documents directory as well
    final appDir = await getApplicationDocumentsDirectory();
    final appFile = File(p.join(appDir.path, fileName));
    await appFile.writeAsBytes(pngBytes);

    if (Platform.isAndroid) {
      final savedPath = await _mediaChannel.invokeMethod<String>('saveImageToGallery', {
        'bytes': pngBytes,
        'fileName': fileName,
        'album': 'RiceWeightManager',
      });
      if (savedPath != null && savedPath.isNotEmpty) {
        return savedPath;
      }
    }

    return appFile.path;
  }

  /// Exports receipt as a high-resolution PNG image with 100% flawless Khmer text shaping
  static Future<File> exportReceiptAsPng({
    required WeighingSessionModel session,
    required List<BagWeightModel> bags,
    required SessionSummaryModel summary,
    bool isSummaryOnly = false,
  }) async {
    final pngBytes = await ReceiptGenerator.generateReceiptImage(
      session: session,
      bags: bags,
      summary: summary,
      isSummaryOnly: isSummaryOnly,
    );

    final modeTag = isSummaryOnly ? 'summary' : 'full';
    final appDir = await getApplicationDocumentsDirectory();
    final fileName =
        'receipt_${modeTag}_#${session.id}_${DateFormat('yyyyMMdd_HHmmss').format(session.date)}.png';
    final file = File(p.join(appDir.path, fileName));
    await file.writeAsBytes(pngBytes);

    if (Platform.isAndroid) {
      try {
        await _mediaChannel.invokeMethod<String>('saveImageToGallery', {
          'bytes': pngBytes,
          'fileName': fileName,
          'album': 'RiceWeightManager',
        });
      } catch (_) {}
    }

    return file;
  }

  /// Shares receipt as a PNG image directly to Telegram, Messenger, etc.
  static Future<void> shareReceiptAsPng({
    required WeighingSessionModel session,
    required List<BagWeightModel> bags,
    required SessionSummaryModel summary,
    bool isSummaryOnly = false,
  }) async {
    final file = await exportReceiptAsPng(
      session: session,
      bags: bags,
      summary: summary,
      isSummaryOnly: isSummaryOnly,
    );
    await Share.shareXFiles(
      [XFile(file.path)],
      text:
          'បង្កាន់ដៃថ្លឹងស្រូវ${isSummaryOnly ? " (សង្ខេប)" : ""} #${session.id} (${session.customerName ?? "អតិថិជនទូទៅ"})',
      subject: 'បង្កាន់ដៃថ្លឹងស្រូវ #${session.id}',
    );
  }
}
