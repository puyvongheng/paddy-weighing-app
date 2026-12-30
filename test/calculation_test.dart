import 'package:flutter_test/flutter_test.dart';
import 'package:rice_weight_manager/features/weighing/domain/weighing_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WeighingCalculation and Controller Tests', () {
    late WeighingController controller;

    setUp(() {
      controller = WeighingController(enableDraftPersistence: false);
    });

    test('Initial state is empty and zeroed', () {
      expect(controller.state.bags.isEmpty, true);
      expect(controller.state.calculation.totalBags, 0);
      expect(controller.state.calculation.grossWeight, 0.0);
      expect(controller.state.calculation.finalAmount, 0);
    });

    test('Add bag weights updates total count and gross weight without rounding', () {
      controller.setPricePerKg(1200);

      controller.addBagWeight(48.5);
      controller.addBagWeight(52.2);
      controller.addBagWeight(50.0);
      controller.addBagWeight(49.3);
      controller.addBagWeight(51.0);

      final state = controller.state;
      expect(state.bags.length, 5);
      expect(state.calculation.totalBags, 5);
      // 48.5 + 52.2 + 50.0 + 49.3 + 51.0 = 251.0 kg
      expect(state.calculation.grossWeight, closeTo(251.0, 0.001));
      // 251.0 * 1200 = 301,200 KHR
      expect(state.calculation.finalAmount, 301200);
    });

    test('Remove bag weight updates total and renumbers remaining bags', () {
      controller.setPricePerKg(1000);
      controller.addBagWeight(50.0);
      controller.addBagWeight(60.0);
      controller.addBagWeight(70.0);

      expect(controller.state.bags.length, 3);
      expect(controller.state.calculation.grossWeight, 180.0);

      // Remove the middle bag (60.0 kg, index 1)
      controller.removeBagWeight(1);

      expect(controller.state.bags.length, 2);
      expect(controller.state.bags[0].bagNumber, 1);
      expect(controller.state.bags[0].weightKg, 50.0);
      expect(controller.state.bags[1].bagNumber, 2);
      expect(controller.state.bags[1].weightKg, 70.0);
      expect(controller.state.calculation.grossWeight, 120.0);
      expect(controller.state.calculation.finalAmount, 120000);
    });

    test('Edit bag weight recalculates totals correctly', () {
      controller.setPricePerKg(1000);
      controller.addBagWeight(50.0);
      controller.addBagWeight(50.0);

      expect(controller.state.calculation.grossWeight, 100.0);

      // Edit bag 1 from 50.0 to 55.5
      controller.editBagWeight(0, 55.5);

      expect(controller.state.calculation.grossWeight, 105.5);
      expect(controller.state.calculation.finalAmount, 105500);
    });

    test('Undo reverses the last action accurately', () {
      controller.setPricePerKg(1000);
      controller.addBagWeight(50.0);
      controller.addBagWeight(50.0);

      expect(controller.state.bags.length, 2);
      expect(controller.state.canUndo, true);

      controller.undo();

      expect(controller.state.bags.length, 1);
      expect(controller.state.calculation.grossWeight, 50.0);
    });

    test('Deduction, charges, discounts and payments calculate remaining balance correctly', () {
      controller.setPricePerKg(1200);
      controller.addBagWeight(100.0);
      controller.addBagWeight(100.0);
      // grossWeight = 200.0 kg

      // Weight deduction of 10 kg
      controller.setWeightDeductionKg(10.0);
      // netWeight = 190.0 kg, grossAmount = 190 * 1200 = 228,000

      // Additional charges: +2000
      controller.setAdditionalCharges(2000);
      // Discount: -5000
      controller.setDiscount(5000);
      // Final amount = 228000 + 2000 - 5000 = 225,000

      // Amount paid: 200,000
      controller.setAmountPaid(200000);

      final calc = controller.state.calculation;
      expect(calc.netWeight, 190.0);
      expect(calc.finalAmount, 225000);
      expect(calc.amountPaid, 200000);
      expect(calc.remaining, 25000);
    });

    test('Percentage deduction calculation works', () {
      controller.setPricePerKg(1000);
      controller.addBagWeight(100.0);
      controller.addBagWeight(100.0);
      // grossWeight = 200.0 kg

      // 5% deduction
      controller.setWeightDeductionPercent(5.0);
      final calc = controller.state.calculation;

      // deduction = 200 * 5% = 10 kg
      expect(calc.totalDeduction, 10.0);
      expect(calc.netWeight, 190.0);
      expect(calc.finalAmount, 190000);
    });
  });
}

