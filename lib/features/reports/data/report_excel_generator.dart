import 'dart:io';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../backup/data/koyframer_storage_service.dart';
import '../../weighing/domain/weighing_session_model.dart';
import '../domain/report_summary_model.dart';

class ReportExcelGenerator {
  static Future<String> generateReportExcel({
    required ReportSummaryModel summary,
    required List<WeighingSessionModel> sessions,
    String shopName = 'កត់ត្រាថ្លឹងស្រូវ',
  }) async {
    final excel = Excel.createExcel();
    final Sheet sheet = excel['របាយការណ៍ថ្លឹងស្រូវ'];
    excel.setDefaultSheet('របាយការណ៍ថ្លឹងស្រូវ');

    // Header styling
    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#16A34A'),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    // Title Row
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).value = TextCellValue(shopName);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1)).value = TextCellValue(
      'របាយការណ៍ចាប់ពី: ${DateFormat('dd/MM/yyyy').format(summary.startDate)} ដល់ ${DateFormat('dd/MM/yyyy').format(summary.endDate)}',
    );

    // Summary Block
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 3)).value = TextCellValue('សរុបប្រតិបត្តិការ');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 3)).value = IntCellValue(summary.totalSessions);

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 4)).value = TextCellValue('សរុបចំនួនបាវ');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 4)).value = IntCellValue(summary.totalBags);

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 5)).value = TextCellValue('សរុបទម្ងន់ (kg)');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 5)).value = DoubleCellValue(summary.totalWeightKg);

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 6)).value = TextCellValue('សរុបប្រាក់ (៛)');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 6)).value = IntCellValue(summary.totalRevenueKhr);

    // Table Column Headers
    final headers = [
      'ល.រ',
      'កាលបរិច្ឆេទ',
      'អតិថិជន',
      'ប្រភេទស្រូវ',
      'តម្លៃ/kg (៛)',
      'ស្ថានភាព',
    ];

    final tableStartRow = 8;
    for (int col = 0; col < headers.length; col++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: tableStartRow));
      cell.value = TextCellValue(headers[col]);
      cell.cellStyle = headerStyle;
    }

    // Table Rows
    for (int i = 0; i < sessions.length; i++) {
      final s = sessions[i];
      final rowIndex = tableStartRow + 1 + i;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex)).value = IntCellValue(i + 1);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex)).value = TextCellValue(
        DateFormat('dd/MM/yyyy HH:mm').format(s.date),
      );
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex)).value = TextCellValue(
        s.customerName ?? 'ទូទៅ',
      );
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex)).value = TextCellValue(
        s.riceTypeName ?? 'មិនបញ្ជាក់',
      );
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex)).value = IntCellValue(s.pricePerKg);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIndex)).value = TextCellValue(
        s.isCompleted ? 'បានបញ្ចប់' : 'ពង្រាង',
      );
    }

    final bytes = excel.save();
    if (bytes == null) throw Exception('បរាជ័យក្នុងការបង្កើតឯកសារ Excel');

    try {
      final file = await KoyframerStorageService.saveReportExcel(bytes, 'rice_report');
      return file.path;
    } catch (_) {
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/rice_report_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(bytes);
      return filePath;
    }
  }
}
