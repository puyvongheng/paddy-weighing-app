import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:rice_weight_manager/features/reports/data/receipt_generator.dart';
import 'package:rice_weight_manager/features/weighing/domain/bag_weight_model.dart';
import 'package:rice_weight_manager/features/weighing/domain/session_summary_model.dart';
import 'package:rice_weight_manager/features/weighing/domain/weighing_session_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Test ReceiptGenerator offline generation', () async {
    final now = DateTime.now();
    final session = WeighingSessionModel(
      id: 1,
      uuid: 'test-uuid-1',
      date: DateTime(2026, 11, 12, 17, 30),
      customerName: 'អតិថិជន សុខា',
      pricePerKg: 1200,
      riceTypeName: 'ផ្ការំដួល',
      createdAt: now,
      updatedAt: now,
    );

    final bags = [
      BagWeightModel(id: 1, sessionId: 1, bagNumber: 1, weightKg: 54.0, createdAt: now),
      BagWeightModel(id: 2, sessionId: 1, bagNumber: 2, weightKg: 56.0, createdAt: now),
      BagWeightModel(id: 3, sessionId: 1, bagNumber: 3, weightKg: 78.0, createdAt: now),
    ];

    final summary = SessionSummaryModel(
      totalBags: 3,
      grossWeightKg: 188.0,
      weightDeductionKg: 0.0,
      netWeightKg: 188.0,
      pricePerKg: 1200,
      grossAmountKhr: 225600,
      discountKhr: 0,
      additionalChargesKhr: 0,
      finalAmountKhr: 225600,
      amountPaidKhr: 0,
      remainingKhr: 225600,
    );

    final pdfBytes = await ReceiptGenerator.generateReceiptPdf(
      session: session,
      bags: bags,
      summary: summary,
      shopName: 'កត់ត្រាថ្លឹងស្រូវ (ភូមិយើង)',
      shopPhone: '012 345 678',
    );

    expect(pdfBytes.isNotEmpty, true);
    await File('test_receipt_output.pdf').writeAsBytes(pdfBytes);
  });
}
