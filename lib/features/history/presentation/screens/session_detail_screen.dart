import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../customers/domain/customer_providers.dart';
import '../../../reports/data/excel_export_service.dart';
import '../../../rice_types/domain/rice_type_providers.dart';
import '../../../settings/domain/currency_settings_provider.dart';
import '../../../weighing/domain/bag_weight_model.dart';
import '../../../weighing/domain/session_summary_model.dart';
import '../../../weighing/domain/weighing_controller.dart';
import '../../../weighing/domain/weighing_providers.dart';
import '../../../weighing/domain/weighing_session_model.dart';
import '../../../weighing/presentation/screens/edit_bag_weight_dialog.dart';

/// Detailed view of a single weighing session with complete bag list, export to Excel/PNG, and full edit/delete capabilities.
class SessionDetailScreen extends ConsumerStatefulWidget {
  final int sessionId;

  const SessionDetailScreen({super.key, required this.sessionId});

  @override
  ConsumerState<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends ConsumerState<SessionDetailScreen> {
  bool _isLoading = false;

  Future<void> _exportExcel(WeighingSessionModel session, List<BagWeightModel> bags, SessionSummaryModel summary) async {
    setState(() => _isLoading = true);
    try {
      await ExcelExportService.shareSessionExcel(
        session: session,
        bags: bags,
        summary: summary,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ បាននាំចេញ Excel (.xlsx) ជោគជ័យ!'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('កំហុសក្នុងការនាំចេញ: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _exportPng(WeighingSessionModel session, List<BagWeightModel> bags, SessionSummaryModel summary) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final choice = await showModalBottomSheet<({bool isSummary, bool saveOnly})>(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'រក្សាទុក ឬ ចែករំលែកវិក្កយបត្រជារូបភាព (.png)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.save_alt_rounded, color: AppColors.brandGreen),
                title: const Text('រក្សាទុកវិក្កយបត្រសង្ខេបចូលទូរស័ព្ទ', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('សង្ខេបទម្ងន់ និងទឹកប្រាក់សរុប (Pictures/RiceWeightManager)'),
                onTap: () => Navigator.of(ctx).pop((isSummary: true, saveOnly: true)),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: Color(0xFF0284C7)),
                title: const Text('រក្សាទុកវិក្កយបត្រពេញចូលទូរស័ព្ទ', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('បង្ហាញបាវទាំងអស់ ${bags.length} បាវ (Pictures/RiceWeightManager)'),
                onTap: () => Navigator.of(ctx).pop((isSummary: false, saveOnly: true)),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.share_outlined, color: AppColors.primary),
                title: const Text('ចែករំលែកវិក្កយបត្រសង្ខេប (Telegram / Messenger)'),
                onTap: () => Navigator.of(ctx).pop((isSummary: true, saveOnly: false)),
              ),
              ListTile(
                leading: const Icon(Icons.share, color: Color(0xFF0284C7)),
                title: const Text('ចែករំលែកវិក្កយបត្រពេញ (Telegram / Messenger)'),
                onTap: () => Navigator.of(ctx).pop((isSummary: false, saveOnly: false)),
              ),
            ],
          ),
        ),
      ),
    );

    if (choice == null || !mounted) return;

    setState(() => _isLoading = true);
    try {
      if (choice.saveOnly) {
        final savedPath = await ExcelExportService.saveReceiptToPhoneGallery(
          session: session,
          bags: bags,
          summary: summary,
          isSummaryOnly: choice.isSummary,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ បានរក្សាទុករូបភាពចូលទូរស័ព្ទ: $savedPath'),
              backgroundColor: AppColors.primary,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } else {
        await ExcelExportService.shareReceiptAsPng(
          session: session,
          bags: bags,
          summary: summary,
          isSummaryOnly: choice.isSummary,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ បាននាំចេញរូបភាពបង្កាន់ដៃ (.png) ជោគជ័យ!'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('កំហុសក្នុងការនាំចេញរូបភាព: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showEditSessionDialog(WeighingSessionModel session) async {
    final repo = ref.read(weighingRepositoryProvider);
    final customers = await ref.read(customersStreamProvider.future);
    final riceTypes = await ref.read(activeRiceTypesStreamProvider.future);

    if (!mounted) return;

    int? selectedCustomerId = session.customerId;
    int? selectedRiceTypeId = session.riceTypeId;
    final priceCtrl = TextEditingController(text: '${session.pricePerKg}');
    final rateCtrl = TextEditingController(
      text: '${session.exchangeRateUsd?.round() ?? ref.read(currencySettingsProvider).exchangeRate.round()}',
    );
    final deductionKgCtrl = TextEditingController(text: '${session.weightDeductionKg}');
    final deductionPercentCtrl = TextEditingController(text: '${session.weightDeductionPercent}');
    final paidCtrl = TextEditingController(text: '${session.amountPaid}');
    final notesCtrl = TextEditingController(text: session.notes ?? '');
    String status = session.status;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            title: Text(
              'កែប្រែព័ត៌មានប្រតិបត្តិការ #${session.id}',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: isDark ? Colors.white : AppColors.textPrimary),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Customer Dropdown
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

                  // Rice Type Dropdown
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

                  // Price per kg & Exchange Rate
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'តម្លៃក្នុង ១kg (៛) *', suffixText: '៛/kg'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 5,
                        child: TextField(
                          controller: rateCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'អត្រា 1\$ = ? ៛', suffixText: '៛'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Deduction Kg & Percent
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: deductionKgCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'កាត់គីឡូ (kg)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: deductionPercentCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'កាត់ (%)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Amount Paid
                  TextField(
                    controller: paidCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'ប្រាក់បានបង់ (៛)'),
                  ),
                  const SizedBox(height: 10),

                  // Status
                  DropdownButtonFormField<String>(
                    value: status,
                    decoration: const InputDecoration(labelText: 'ស្ថានភាពប្រតិបត្តិការ'),
                    items: const [
                      DropdownMenuItem(value: 'completed', child: Text('បានបញ្ចប់ (Completed)')),
                      DropdownMenuItem(value: 'draft', child: Text('ពង្រាង (Draft)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => status = val);
                    },
                  ),
                  const SizedBox(height: 10),

                  // Notes
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(labelText: 'ចំណាំផ្សេងៗ'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('បោះបង់'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final price = int.tryParse(priceCtrl.text.trim()) ?? session.pricePerKg;
                  final rate = double.tryParse(rateCtrl.text.trim()) ?? session.exchangeRateUsd;
                  final dedKg = double.tryParse(deductionKgCtrl.text.trim()) ?? 0.0;
                  final dedPct = double.tryParse(deductionPercentCtrl.text.trim()) ?? 0.0;
                  final paid = int.tryParse(paidCtrl.text.trim()) ?? 0;

                  final custName = customers.where((c) => c.id == selectedCustomerId).firstOrNull?.name;
                  final riceName = riceTypes.where((r) => r.id == selectedRiceTypeId).firstOrNull?.name;

                  final updatedSession = session.copyWith(
                    customerId: selectedCustomerId,
                    customerName: custName,
                    riceTypeId: selectedRiceTypeId,
                    riceTypeName: riceName,
                    pricePerKg: price,
                    weightDeductionKg: dedKg,
                    weightDeductionPercent: dedPct,
                    amountPaid: paid,
                    exchangeRateUsd: rate,
                    status: status,
                    notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  );

                  await repo.updateSession(updatedSession);
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                },
                child: const Text('រក្សាទុក'),
              ),
            ],
          );
        },
      ),
    );

    if (updated == true && mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ បានកែប្រែព័ត៌មានប្រតិបត្តិការជោគជ័យ!'), backgroundColor: AppColors.primary),
      );
    }
  }

  Future<void> _continueInKeypad(WeighingSessionModel session, List<BagWeightModel> bags) async {
    final confirm = await ConfirmDialog.show(
      context: context,
      title: 'ថ្លឹងបន្តលើផ្ទាំងចុចលេខ (Keypad)',
      message: 'តើអ្នកចង់ផ្ទុកទិន្នន័យប្រតិបត្តិការ #${session.id} (${bags.length} បាវ) ទៅកាន់ផ្ទាំងចុចលេខដើម្បីថ្លឹងបន្តមែនទេ?',
      confirmText: 'ថ្លឹងបន្ត',
    );

    if (confirm) {
      final controller = ref.read(weighingControllerProvider.notifier);
      controller.loadSession(
        sessionId: session.id,
        uuid: session.uuid,
        customerId: session.customerId,
        customerName: session.customerName,
        riceTypeId: session.riceTypeId,
        riceTypeName: session.riceTypeName,
        pricePerKg: session.pricePerKg,
        date: session.date,
        bags: bags
            .map((b) => BagWeightEntry(
                  bagNumber: b.bagNumber,
                  weightKg: b.weightKg,
                  createdAt: b.createdAt,
                ))
            .toList(),
        weightDeductionKg: session.weightDeductionKg,
        weightDeductionPercent: session.weightDeductionPercent,
        deductionIsPercent: session.weightDeductionPercent > 0,
        additionalCharges: session.additionalCharges,
        discount: session.discount,
        amountPaid: session.amountPaid,
        exchangeRateUsd: session.exchangeRateUsd,
        notes: session.notes ?? '',
        status: SessionStatus.draft,
      );

      if (mounted) {
        context.go('/weighing');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ បានផ្ទុក ${bags.length} បាវ (ប្រតិបត្តិការ #${session.id}) ទៅកាន់ផ្ទាំងចុចលេខរួចរាល់!'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(weighingRepositoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        title: Text('ព័ត៌មានលម្អិត #${widget.sessionId}', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.print_outlined),
            tooltip: 'បង្កាន់ដៃ / បោះពុម្ព',
            onPressed: () => context.push('/receipt/${widget.sessionId}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            tooltip: 'លុបប្រតិបត្តិការ',
            onPressed: () async {
              final confirm = await ConfirmDialog.show(
                context: context,
                title: 'លុបប្រតិបត្តិការ',
                message: 'តើអ្នកប្រាកដជាចង់លុបប្រតិបត្តិការ #${widget.sessionId} និងទិន្នន័យបាវទាំងអស់នេះមែនទេ?',
                confirmText: 'លុប',
                isDanger: true,
              );
              if (confirm) {
                await repo.deleteSession(widget.sessionId);
                if (context.mounted) {
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('បានលុបប្រតិបត្តិការជោគជ័យ!'), backgroundColor: AppColors.primary),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: Future.wait([
          repo.getSessionById(widget.sessionId),
          repo.getBagsBySession(widget.sessionId),
          repo.calculateSessionSummary(widget.sessionId),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting || _isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Text('កំហុស: ${snapshot.error}'));
          }

          final session = snapshot.data![0] as WeighingSessionModel?;
          final bags = snapshot.data![1] as List<BagWeightModel>? ?? [];
          final summary = snapshot.data![2] as SessionSummaryModel?;

          if (session == null || summary == null) {
            return const Center(child: Text('រកមិនឃើញទិន្នន័យប្រតិបត្តិការនេះទេ'));
          }

          final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
          final timeFormat = DateFormat('HH:mm:ss');
          final currencySettings = ref.watch(currencySettingsProvider);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Session Header Card
                Card(
                  margin: EdgeInsets.zero,
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                    side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                session.customerName ?? 'អតិថិជនទូទៅ',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: session.status == 'completed'
                                    ? AppColors.statusPaidBackground
                                    : AppColors.statusPartialBackground,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                session.status == 'completed' ? 'បានបញ្ចប់' : 'ពង្រាង',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: session.status == 'completed'
                                      ? AppColors.statusPaid
                                      : AppColors.statusPartial,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              dateFormat.format(session.date),
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                            if (session.riceTypeName != null) ...[
                              const SizedBox(width: 14),
                              const Icon(Icons.grass, size: 14, color: AppColors.primary),
                              const SizedBox(width: 4),
                              Text(
                                session.riceTypeName!,
                                style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ],
                        ),
                        if (session.notes != null && session.notes!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'ចំណាំ: ${session.notes!}',
                            style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.black87, fontStyle: FontStyle.italic),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 2. Summary KPI Metrics Card
                Card(
                  margin: EdgeInsets.zero,
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                    side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: _buildMetricTile('ចំនួនបាវ', '${summary.totalBags} បាវ', AppColors.brandGreen, isDark)),
                            const SizedBox(width: 8),
                            Expanded(child: _buildMetricTile('ទម្ងន់សរុប', '${summary.grossWeightKg.toStringAsFixed(1)} kg', isDark ? Colors.white : AppColors.textPrimary, isDark)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _buildMetricTile('តម្លៃក្នុង ១kg', '${CurrencyFormatter.formatKhr(session.pricePerKg)}/kg', isDark ? Colors.white70 : AppColors.textSecondary, isDark)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildMetricTile(
                                'ទឹកប្រាក់សរុប',
                                currencySettings.formatKhrAmount(summary.finalAmountKhr, customRate: session.exchangeRateUsd),
                                AppColors.brandGreen,
                                isDark,
                              ),
                            ),
                          ],
                        ),
                        if (session.exchangeRateUsd != null && session.exchangeRateUsd! > 0) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                'អត្រាប្តូរប្រាក់: 1\$ = ${CurrencyFormatter.formatNumber(session.exchangeRateUsd!.round())} ៛',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ],
                        if (summary.weightDeductionKg > 0 || session.weightDeductionPercent > 0) ...[
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('ការកាត់កង:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                              Text(
                                '-${summary.weightDeductionKg.toStringAsFixed(1)} kg (${session.weightDeductionPercent}%)',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.error),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('ទម្ងន់សុទ្ធ:', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                              Text(
                                '${summary.netWeightKg.toStringAsFixed(1)} kg',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textPrimary),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 3. Quick Action Buttons (Excel, PNG, Edit, Continue)
                Row(
                  children: [
                    // Export Excel (.xlsx)
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.table_view_outlined, size: 18),
                        label: const Text('Excel (.xlsx)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF15803D),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _exportExcel(session, bags, summary),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Export Image (.png)
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.image_outlined, size: 18),
                        label: const Text('រូបភាព (.png)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _exportPng(session, bags, summary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Edit Session
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('កែប្រែទិន្នន័យ'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark ? Colors.white : AppColors.textPrimary,
                          side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _showEditSessionDialog(session),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Continue in Keypad
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.dialpad, size: 18, color: AppColors.brandGreen),
                        label: const Text('ថ្លឹងបន្តលើ Keypad', style: TextStyle(color: AppColors.brandGreen)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.brandGreen),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _continueInKeypad(session, bags),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 4. Bags Detail Table
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'តារាងបាវស្រូវ (${bags.length} បាវ)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.add, size: 16, color: AppColors.brandGreen),
                      label: const Text('បន្ថែមបាវ', style: TextStyle(color: AppColors.brandGreen, fontSize: 13)),
                      onPressed: () async {
                        final textController = TextEditingController();
                        final add = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
                            title: const Text('បន្ថែមបាវថ្មី'),
                            content: TextField(
                              controller: textController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              autofocus: true,
                              decoration: const InputDecoration(labelText: 'ទម្ងន់បាវ (kg)', suffixText: 'kg'),
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('បោះបង់')),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('បន្ថែម'),
                              ),
                            ],
                          ),
                        );
                        if (add == true) {
                          final w = double.tryParse(textController.text.trim());
                          if (w != null && w > 0) {
                            await repo.addBagWeight(session.id, bags.length + 1, w);
                            if (mounted) setState(() {});
                          }
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Bag table container
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
                  ),
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF18181B) : AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(AppConstants.cardBorderRadius),
                            topRight: Radius.circular(AppConstants.cardBorderRadius),
                          ),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 48, child: Text('ល.រ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                            const Expanded(child: Text('ទម្ងន់ (kg)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                            const SizedBox(width: 80, child: Text('ម៉ោងកត់', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                            const SizedBox(width: 70, child: Text('សកម្មភាព', textAlign: TextAlign.end, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                          ],
                        ),
                      ),
                      // Rows
                      if (bags.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Center(child: Text('មិនមានទិន្នន័យបាវទេ', style: TextStyle(color: AppColors.textSecondary))),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: bags.length,
                          separatorBuilder: (_, __) => Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border.withValues(alpha: 0.5)),
                          itemBuilder: (context, index) {
                            final bag = bags[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 48,
                                    child: Text('#${bag.bagNumber}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.brandGreen, fontSize: 13)),
                                  ),
                                  Expanded(
                                    child: Text(
                                      '${bag.weightKg.toStringAsFixed(1)} kg',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isDark ? Colors.white : AppColors.textPrimary),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 80,
                                    child: Text(timeFormat.format(bag.createdAt), style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                  ),
                                  SizedBox(
                                    width: 70,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        // Edit Bag
                                        InkWell(
                                          onTap: () async {
                                            final newWeight = await EditBagWeightDialog.show(
                                              context: context,
                                              bagNumber: bag.bagNumber,
                                              currentWeight: bag.weightKg,
                                            );
                                            if (newWeight != null) {
                                              await repo.updateBagWeight(bag.id, newWeight);
                                              if (mounted) setState(() {});
                                            }
                                          },
                                          child: const Padding(
                                            padding: EdgeInsets.all(4.0),
                                            child: Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        // Delete Bag
                                        InkWell(
                                          onTap: () async {
                                            final confirm = await ConfirmDialog.show(
                                              context: context,
                                              title: 'លុបបាវ #${bag.bagNumber}',
                                              message: 'តើអ្នកប្រាកដជាចង់លុបបាវ #${bag.bagNumber} (${bag.weightKg} kg) មែនទេ?',
                                              confirmText: 'លុប',
                                              isDanger: true,
                                            );
                                            if (confirm) {
                                              await repo.deleteBagWeight(bag.id);
                                              if (mounted) setState(() {});
                                            }
                                          },
                                          child: const Padding(
                                            padding: EdgeInsets.all(4.0),
                                            child: Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

