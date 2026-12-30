import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../customers/domain/customer_providers.dart';
import '../../../rice_types/domain/rice_type_providers.dart';
import '../../../settings/domain/currency_settings.dart';
import '../../../settings/domain/currency_settings_provider.dart';
import '../../domain/weighing_providers.dart';
import '../../domain/weighing_session_model.dart';

/// Clean, reusable dialog to save an active weighing session as either a draft or a completed transaction.
class SaveSessionDialog {
  static Future<int?> show({
    required BuildContext context,
    required WidgetRef ref,
  }) async {
    final state = ref.read(weighingControllerProvider);
    if (state.bags.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ មិនទាន់មានទិន្នន័យបាវសម្រាប់រក្សាទុកទេ! សូមបញ្ចូលបាវជាមុនសិន។'),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 2),
        ),
      );
      return null;
    }

    final repo = ref.read(weighingRepositoryProvider);
    final customers = await ref.read(customersStreamProvider.future);
    final riceTypes = await ref.read(activeRiceTypesStreamProvider.future);

    if (!context.mounted) return null;

    int? selectedCustomerId = state.customerId;
    int? selectedRiceTypeId = state.riceTypeId;
    final currencySettings = ref.read(currencySettingsProvider);
    final initialRate = state.exchangeRateUsd ?? currencySettings.exchangeRate;
    final priceCtrl = TextEditingController(
      text: '${state.pricePerKg > 0 ? state.pricePerKg : AppConstants.defaultRicePriceKhr}',
    );
    final rateCtrl = TextEditingController(
      text: '${initialRate.round()}',
    );
    final notesCtrl = TextEditingController(text: state.notes);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final calc = state.calculation;
    final isContinuingExisting = state.sessionId != null;
    bool saveAsCopy = false;
    bool continueWeighing = false;

    Future<int> performSave({required String status}) async {
      final price = int.tryParse(priceCtrl.text.trim()) ?? state.pricePerKg;
      final currentRate = double.tryParse(rateCtrl.text.trim()) ?? initialRate;
      final notesText = notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim();
      final bagWeights = state.bags.map((b) => b.weightKg).toList();
      final controller = ref.read(weighingControllerProvider.notifier);

      int resultSessionId;
      if (isContinuingExisting && !saveAsCopy) {
        final existing = await repo.getSessionById(state.sessionId!);
        if (existing != null) {
          await repo.updateSession(
            WeighingSessionModel(
              id: existing.id,
              uuid: existing.uuid,
              customerId: selectedCustomerId,
              riceTypeId: selectedRiceTypeId,
              pricePerKg: price,
              date: existing.date,
              weightDeductionKg: state.weightDeductionKg,
              weightDeductionPercent: state.weightDeductionPercent,
              additionalCharges: state.additionalCharges,
              discount: state.discount,
              amountPaid: state.amountPaid,
              exchangeRateUsd: currentRate,
              status: status,
              notes: notesText,
              createdAt: existing.createdAt,
              updatedAt: DateTime.now(),
            ),
          );
          await repo.replaceSessionBags(existing.id, bagWeights);
          resultSessionId = existing.id;
        } else {
          resultSessionId = await repo.createSession(
            customerId: selectedCustomerId,
            riceTypeId: selectedRiceTypeId,
            pricePerKg: price,
            date: DateTime.now(),
            weightDeductionKg: state.weightDeductionKg,
            weightDeductionPercent: state.weightDeductionPercent,
            additionalCharges: state.additionalCharges,
            discount: state.discount,
            amountPaid: state.amountPaid,
            exchangeRateUsd: currentRate,
            status: status,
            notes: notesText,
          );
          await repo.replaceSessionBags(resultSessionId, bagWeights);
        }
      } else {
        resultSessionId = await repo.createSession(
          customerId: selectedCustomerId,
          riceTypeId: selectedRiceTypeId,
          pricePerKg: price,
          date: DateTime.now(),
          weightDeductionKg: state.weightDeductionKg,
          weightDeductionPercent: state.weightDeductionPercent,
          additionalCharges: state.additionalCharges,
          discount: state.discount,
          amountPaid: state.amountPaid,
          exchangeRateUsd: currentRate,
          status: status,
          notes: notesText,
        );
        await repo.replaceSessionBags(resultSessionId, bagWeights);
      }

      if (continueWeighing) {
        final customerName = customers.where((c) => c.id == selectedCustomerId).firstOrNull?.name;
        final riceTypeName = riceTypes.where((t) => t.id == selectedRiceTypeId).firstOrNull?.name;
        controller.setCustomer(selectedCustomerId, customerName);
        if (selectedRiceTypeId != null) {
          controller.setRiceType(selectedRiceTypeId!, riceTypeName, price);
        } else {
          controller.setPricePerKg(price);
        }
        controller.setExchangeRate(currentRate);
        controller.setSessionId(resultSessionId);
      } else {
        controller.resetSession();
      }

      return resultSessionId;
    }

    final savedSessionId = await showDialog<int?>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final p = int.tryParse(priceCtrl.text.trim()) ?? state.pricePerKg;
          final totalAmountKhr = (calc.grossWeight * p).round();
          final currentRate = double.tryParse(rateCtrl.text.trim()) ?? initialRate;
          final usdAmount = currentRate > 0 ? (totalAmountKhr / currentRate) : 0.0;
          final formattedTotal = currencySettings.currency == AppCurrency.usd
              ? '${CurrencyFormatter.formatUsdFromDouble(usdAmount)} (${CurrencyFormatter.formatKhr(totalAmountKhr)})'
              : (currentRate > 0
                  ? '${CurrencyFormatter.formatKhr(totalAmountKhr)} (${CurrencyFormatter.formatUsdFromDouble(usdAmount)})'
                  : CurrencyFormatter.formatKhr(totalAmountKhr));

          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            title: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: AppColors.brandGreen, size: 24),
                const SizedBox(width: 8),
                Text(
                  'បញ្ចប់ & រក្សាទុកប្រតិបត្តិការ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // KPI Summary Card in Dialog
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('ចំនួនបាវសរុប:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                            Text(
                              '${calc.totalBags} បាវ',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.brandGreen),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('ទម្ងន់សរុប:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                            Text('${calc.grossWeight.toStringAsFixed(1)} kg', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const Divider(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('ទឹកប្រាក់សរុប:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            Flexible(
                              child: Text(
                                formattedTotal,
                                textAlign: TextAlign.end,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.brandGreen),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Customer dropdown
                  DropdownButtonFormField<int?>(
                    value: selectedCustomerId,
                    decoration: const InputDecoration(labelText: 'អតិថិជន'),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('ទូទៅ (មិនបញ្ជាក់)')),
                      ...customers.map((c) => DropdownMenuItem<int?>(value: c.id, child: Text(c.name))),
                    ],
                    onChanged: (val) => setDialogState(() => selectedCustomerId = val),
                  ),
                  const SizedBox(height: 10),

                  // Rice type dropdown
                  DropdownButtonFormField<int?>(
                    value: selectedRiceTypeId,
                    decoration: const InputDecoration(labelText: 'ប្រភេទស្រូវ'),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('មិនបញ្ជាក់')),
                      ...riceTypes.map((t) => DropdownMenuItem<int?>(value: t.id, child: Text(t.name))),
                    ],
                    onChanged: (val) {
                      setDialogState(() {
                        selectedRiceTypeId = val;
                        final t = riceTypes.where((x) => x.id == val).firstOrNull;
                        if (t != null) {
                          priceCtrl.text = '${t.defaultPricePerKg}';
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 10),

                  // Price per kg & Exchange rate
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'តម្លៃក្នុង ១kg (៛) *',
                            suffixText: '៛/kg',
                          ),
                          onChanged: (_) => setDialogState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 5,
                        child: TextField(
                          controller: rateCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'អត្រា 1\$ = ? ៛',
                            suffixText: '៛',
                            hintText: '4100',
                          ),
                          onChanged: (_) => setDialogState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Notes
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ចំណាំផ្សេងៗ (បើមាន)',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Save mode selector when continuing an existing session
                  if (isContinuingExisting) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF18181B) : const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (isDark ? AppColors.brandGreen : AppColors.primary).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ជម្រើសរក្សាទុក (ប្រតិបត្តិការ #${state.sessionId}):',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? const Color(0xFF4ADE80) : AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: ChoiceChip(
                                  label: const SizedBox(
                                    width: double.infinity,
                                    child: Text(
                                      'Save ធម្មតា (កែប្រែចាស់)',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  selected: !saveAsCopy,
                                  selectedColor: AppColors.brandGreen.withValues(alpha: 0.25),
                                  onSelected: (val) {
                                    if (val) setDialogState(() => saveAsCopy = false);
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ChoiceChip(
                                  label: const SizedBox(
                                    width: double.infinity,
                                    child: Text(
                                      'Save Copy (ចម្លងថ្មី)',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  selected: saveAsCopy,
                                  selectedColor: const Color(0xFF0284C7).withValues(alpha: 0.25),
                                  onSelected: (val) {
                                    if (val) setDialogState(() => saveAsCopy = true);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // Continue weighing option (keep bags on screen after save)
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: continueWeighing
                            ? AppColors.brandGreen
                            : (isDark ? AppColors.darkBorder : AppColors.border),
                      ),
                    ),
                    child: CheckboxListTile(
                      value: continueWeighing,
                      activeColor: AppColors.brandGreen,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      dense: true,
                      title: const Text(
                        'បន្តថ្លឹងទៀត (មិនសម្អាតតារាង)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        continueWeighing
                            ? 'រក្សាទុកចូលប្រវត្តិ ហើយរក្សាបាវទុកបន្តថ្លឹងទៀត'
                            : 'រក្សាទុករួច សម្អាតអេក្រង់សម្រាប់ថ្លឹងថ្មី',
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      onChanged: (val) => setDialogState(() => continueWeighing = val ?? false),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(null),
                child: const Text('បោះបង់'),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.edit_note, size: 18),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFD97706),
                  side: const BorderSide(color: Color(0xFFD97706)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onPressed: () async {
                  final sessionId = await performSave(status: 'draft');
                  if (ctx.mounted) Navigator.of(ctx).pop(sessionId);
                },
                label: const Text('រក្សាទុកជាពង្រាង'),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.check, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                onPressed: () async {
                  final sessionId = await performSave(status: 'completed');
                  if (ctx.mounted) Navigator.of(ctx).pop(sessionId);
                },
                label: Text(
                  isContinuingExisting && saveAsCopy
                      ? 'Save Copy ផ្លូវការ'
                      : 'រក្សាទុកជាផ្លូវការ',
                ),
              ),
            ],
          );
        },
      ),
    );

    if (savedSessionId != null && context.mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.brandGreen, size: 28),
              SizedBox(width: 8),
              Text('រក្សាទុកជោគជ័យ! 🎉', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            ],
          ),
          content: Text(
            continueWeighing
                ? 'បានរក្សាទុកប្រតិបត្តិការ #$savedSessionId ដោយជោគជ័យ។\nទិន្នន័យបាវទាំងអស់ត្រូវបានរក្សាទុកលើអេក្រង់ ដើម្បីបន្តថ្លឹងទៀត។'
                : 'បានរក្សាទុកប្រតិបត្តិការ #$savedSessionId ទៅក្នុងប្រព័ន្ធដោយជោគជ័យ។\nផ្ទាំងចុចលេខត្រូវបានសម្អាតរួចរាល់ សម្រាប់ថ្លឹងស្រូវអតិថិជនបន្ទាប់។',
            style: const TextStyle(fontSize: 14),
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.print_outlined, size: 16),
              label: const Text('បង្កាន់ដៃ'),
              onPressed: () {
                Navigator.of(ctx).pop();
                context.push('/receipt/$savedSessionId');
              },
            ),
            TextButton.icon(
              icon: const Icon(Icons.history, size: 16),
              label: const Text('ប្រតិបត្តិការ'),
              onPressed: () {
                Navigator.of(ctx).pop();
                context.go('/history');
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(continueWeighing ? 'បន្តថ្លឹងទៀត' : 'ថ្លឹងស្រូវថ្មី'),
            ),
          ],
        ),
      );
    }

    return savedSessionId;
  }
}
