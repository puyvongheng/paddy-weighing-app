import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../customers/domain/customer_providers.dart';
import '../../../rice_types/domain/rice_type_providers.dart';
import '../../domain/weighing_providers.dart';
import '../widgets/bag_weight_table.dart';
import '../widgets/calculation_summary.dart';
import '../widgets/weight_input_section.dart';
import 'edit_bag_weight_dialog.dart';

/// The core weighing screen matching the Cambodian rice trading mobile UI.
class WeighingScreen extends ConsumerStatefulWidget {
  const WeighingScreen({super.key, this.sessionId});

  final int? sessionId;

  @override
  ConsumerState<WeighingScreen> createState() => _WeighingScreenState();
}

class _WeighingScreenState extends ConsumerState<WeighingScreen> {
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(weighingControllerProvider);
      _priceController.text = state.pricePerKg > 0 ? '${state.pricePerKg}' : '${AppConstants.defaultRicePriceKhr}';
      if (state.pricePerKg == 0) {
        ref.read(weighingControllerProvider.notifier).setPricePerKg(AppConstants.defaultRicePriceKhr);
      }
    });
  }

  @override
  void dispose() {
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final state = ref.read(weighingControllerProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: state.date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      ref.read(weighingControllerProvider.notifier).setDate(picked);
    }
  }

  Future<void> _showAddCustomerDialog() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('បន្ថែមអតិថិជនថ្មី'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'ឈ្មោះអតិថិជន *'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'លេខទូរស័ព្ទ'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('បោះបង់'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('បន្ថែម'),
          ),
        ],
      ),
    );

    if (added == true) {
      final repo = ref.read(customerRepositoryProvider);
      final id = await repo.insert(
        name: nameCtrl.text.trim(),
        phone: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
      );
      ref.read(weighingControllerProvider.notifier).setCustomer(id, nameCtrl.text.trim());
    }
  }

  Future<void> _saveSession() async {
    final state = ref.read(weighingControllerProvider);
    if (state.bags.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('សូមបញ្ចូលទម្ងន់បាវយ៉ាងតិច 1 បាវ'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(weighingRepositoryProvider);
      final price = int.tryParse(_priceController.text.trim()) ?? state.pricePerKg;

      final sessionId = await repo.createSession(
        customerId: state.customerId,
        riceTypeId: state.riceTypeId,
        pricePerKg: price,
        date: state.date,
        weightDeductionKg: state.weightDeductionKg,
        weightDeductionPercent: state.weightDeductionPercent,
        additionalCharges: state.additionalCharges,
        discount: state.discount,
        amountPaid: state.amountPaid,
        exchangeRateUsd: state.exchangeRateUsd,
        status: 'completed',
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );

      // Add bag weights
      final bagWeights = state.bags.map((b) => b.weightKg).toList();
      await repo.replaceSessionBags(sessionId, bagWeights);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('បានរក្សាទុកដោយជោគជ័យ! 🎉'),
          backgroundColor: AppColors.primary,
        ),
      );

      // Reset for next session
      ref.read(weighingControllerProvider.notifier).resetSession();
      _priceController.text = '${AppConstants.defaultRicePriceKhr}';
      _notesController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('កំហុសក្នុងការរក្សាទុក: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _clearAll() async {
    final confirm = await ConfirmDialog.show(
      context: context,
      title: 'សម្អាតទិន្នន័យ',
      message: 'តើអ្នកប្រាកដជាចង់សម្អាតទិន្នន័យថ្លឹងទាំងអស់នេះមែនទេ?',
      confirmText: 'សម្អាត',
      isDanger: true,
    );
    if (confirm) {
      ref.read(weighingControllerProvider.notifier).resetSession();
      _priceController.text = '${AppConstants.defaultRicePriceKhr}';
      _notesController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(weighingControllerProvider);
    final customersAsync = ref.watch(customersStreamProvider);
    final riceTypesAsync = ref.watch(activeRiceTypesStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF000000) : AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF000000) : null,
            gradient: isDark
                ? null
                : const LinearGradient(
                    colors: [Color(0xFF15803D), Color(0xFF16A34A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  if (Navigator.of(context).canPop())
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  const Expanded(
                    child: Text(
                      'កត់ត្រាថ្លឹងស្រូវថ្មី',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (state.canUndo)
                    IconButton(
                      icon: const Icon(Icons.undo, color: Colors.white),
                      tooltip: 'មិនធ្វើវិញ (Undo)',
                      onPressed: () => ref.read(weighingControllerProvider.notifier).undo(),
                    ),
                  IconButton(
                    icon: const Icon(Icons.receipt_long, color: Colors.white),
                    tooltip: 'ប្រវត្តិ',
                    onPressed: () => context.go('/history'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Form Card matching screenshot
              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF09090B) : Colors.white,
                  borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                  border: Border.all(color: isDark ? const Color(0xFF27272A) : AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  children: [
                    // Row 1: Date (កាលបរិច្ឆេទ)
                    InkWell(
                      onTap: () => _selectDate(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 20, color: AppColors.primary),
                            const SizedBox(width: 10),
                            const Text(
                              'កាលបរិច្ឆេទ',
                              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    DateFormat('dd-MM-yyyy').format(state.date),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: isDark ? Colors.white : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textSecondary),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),

                    // Row 2: Customer / Location (ឈ្មោះអតិថិជន)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          const Icon(Icons.person_outline, size: 20, color: AppColors.primary),
                          const SizedBox(width: 10),
                          const Text(
                            'ឈ្មោះអតិថិជន',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                          const Spacer(),
                          customersAsync.when(
                            data: (customers) => DropdownButtonHideUnderline(
                              child: DropdownButton<int?>(
                                value: state.customerId,
                                hint: const Text('ជ្រើសរើសអតិថិជន', style: TextStyle(fontSize: 13)),
                                items: [
                                  const DropdownMenuItem<int?>(
                                    value: null,
                                    child: Text('ទូទៅ (មិនបញ្ជាក់)', style: TextStyle(fontSize: 13)),
                                  ),
                                  ...customers.map(
                                    (c) => DropdownMenuItem<int?>(
                                      value: c.id,
                                      child: Text(c.name, style: const TextStyle(fontSize: 13)),
                                    ),
                                  ),
                                ],
                                onChanged: (id) {
                                  final name = customers.where((c) => c.id == id).firstOrNull?.name;
                                  ref.read(weighingControllerProvider.notifier).setCustomer(id, name);
                                },
                              ),
                            ),
                            loading: () => const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                            error: (_, __) => const Text('កំហុស'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 22),
                            tooltip: 'បន្ថែមអតិថិជនថ្មី',
                            onPressed: _showAddCustomerDialog,
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),

                    // Row 3: Rice Type (ប្រភេទស្រូវ)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          const Icon(Icons.grass, size: 20, color: AppColors.primary),
                          const SizedBox(width: 10),
                          const Text(
                            'ប្រភេទស្រូវ',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                          const Spacer(),
                          riceTypesAsync.when(
                            data: (types) => DropdownButtonHideUnderline(
                              child: DropdownButton<int?>(
                                value: state.riceTypeId,
                                hint: const Text('ជ្រើសរើសពូជស្រូវ', style: TextStyle(fontSize: 13)),
                                items: types.map(
                                  (t) => DropdownMenuItem<int?>(
                                    value: t.id,
                                    child: Text(t.name, style: const TextStyle(fontSize: 13)),
                                  ),
                                ).toList(),
                                onChanged: (id) {
                                  final selected = types.where((t) => t.id == id).firstOrNull;
                                  if (selected != null) {
                                    ref.read(weighingControllerProvider.notifier).setRiceType(
                                      selected.id,
                                      selected.name,
                                      selected.defaultPricePerKg,
                                    );
                                    _priceController.text = '${selected.defaultPricePerKg}';
                                  }
                                },
                              ),
                            ),
                            loading: () => const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                            error: (_, __) => const Text('កំហុស'),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),

                    // Row 4: Price per kg & Notes
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        children: [
                          const Icon(Icons.monetization_on_outlined, size: 20, color: AppColors.secondaryDark),
                          const SizedBox(width: 10),
                          const Text(
                            'តម្លៃ/kg (៛)',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 38,
                              child: TextField(
                                controller: _priceController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isDark ? Colors.white : AppColors.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  filled: true,
                                  fillColor: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
                                  ),
                                ),
                                onChanged: (val) {
                                  final p = int.tryParse(val.trim());
                                  if (p != null) {
                                    ref.read(weighingControllerProvider.notifier).setPricePerKg(p);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Bag Weight Input Section
              WeightInputSection(
                onAddWeight: (weight) {
                  ref.read(weighingControllerProvider.notifier).addBagWeight(weight);
                },
              ),
              const SizedBox(height: 12),

              // Live Bag Weight Table
              BagWeightTable(
                bags: state.bags,
                onEditBag: (index, currentWeight) async {
                  final newWeight = await EditBagWeightDialog.show(
                    context: context,
                    bagNumber: index + 1,
                    currentWeight: currentWeight,
                  );
                  if (newWeight != null) {
                    ref.read(weighingControllerProvider.notifier).editBagWeight(index, newWeight);
                  }
                },
                onDeleteBag: (index) async {
                  final confirm = await ConfirmDialog.show(
                    context: context,
                    title: 'លុបទិន្នន័យបាវ',
                    message: 'តើអ្នកចង់លុបទិន្នន័យបាវទី ${index + 1} នេះមែនទេ?',
                    confirmText: 'លុប',
                    isDanger: true,
                  );
                  if (confirm) {
                    ref.read(weighingControllerProvider.notifier).removeBagWeight(index);
                  }
                },
              ),
              const SizedBox(height: 12),

              // Live Calculation Summary Card
              CalculationSummaryCard(
                calculation: state.calculation,
                onDeductionChanged: (kg, pct, isPct) {
                  if (isPct) {
                    ref.read(weighingControllerProvider.notifier).setWeightDeductionPercent(pct);
                  } else {
                    ref.read(weighingControllerProvider.notifier).setWeightDeductionKg(kg);
                  }
                },
                onChargesChanged: (c) => ref.read(weighingControllerProvider.notifier).setAdditionalCharges(c),
                onDiscountChanged: (d) => ref.read(weighingControllerProvider.notifier).setDiscount(d),
                onPaidChanged: (p) => ref.read(weighingControllerProvider.notifier).setAmountPaid(p),
              ),
              const SizedBox(height: 16),

              // Bottom Action Buttons matching screenshot
              Row(
                children: [
                  // Red outlined button: "សម្អាតទាំងអស់"
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: state.bags.isEmpty ? null : _clearAll,
                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                      label: const Text(
                        'សម្អាតទាំងអស់',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.error, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Green filled button: "រក្សាទុក"
                  Expanded(
                    flex: 3,
                    child: PrimaryActionButton(
                      text: 'រក្សាទុក',
                      icon: const Icon(Icons.check, color: Colors.white),
                      isLoading: _isSaving,
                      onPressed: state.bags.isEmpty ? null : _saveSession,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
