import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../reports/data/excel_export_service.dart';
import '../../../weighing/domain/weighing_controller.dart';
import '../../../weighing/domain/weighing_providers.dart';
import '../../../weighing/domain/weighing_session_model.dart';

/// History screen displaying all past weighing records with search and filter.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatus = 'all'; // all, completed, draft

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(allSessionsStreamProvider);
    final activeWeighing = ref.watch(weighingControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Check if there is an active ongoing weighing session (ពុងបូកលូវៗតែមិនទានបានបញ្ចប់)
    final hasActiveDraft = activeWeighing.bags.isNotEmpty && activeWeighing.status == SessionStatus.draft;
    final activeMatchesSearch = _searchQuery.isEmpty ||
        (activeWeighing.customerName ?? 'អតិថិជនទូទៅ').toLowerCase().contains(_searchQuery);
    final showActiveDraft = hasActiveDraft && activeMatchesSearch && (_selectedStatus == 'all' || _selectedStatus == 'draft');

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        title: const Text('ប្រវត្តិប្រតិបត្តិការ', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            color: isDark ? AppColors.darkBackground : Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              children: [
                // Search bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'ស្វែងរកតាមឈ្មោះអតិថិជន...',
                    hintStyle: TextStyle(fontSize: 14, color: isDark ? AppColors.textOnDarkSecondary : AppColors.textSecondary),
                    prefixIcon: Icon(Icons.search, color: isDark ? AppColors.brandGreen : AppColors.primary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: isDark ? AppColors.darkSurface : AppColors.surfaceVariant,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: isDark ? AppColors.darkBorder : Colors.transparent),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: isDark ? AppColors.darkBorder : Colors.transparent),
                    ),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
                ),
                const SizedBox(height: 8),

                // Status Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'ទាំងអស់', isDark),
                      const SizedBox(width: 8),
                      _buildFilterChip('completed', 'បានបញ្ចប់', isDark),
                      const SizedBox(width: 8),
                      _buildFilterChip('draft', hasActiveDraft ? 'ពង្រាង (មានកំពុងថ្លឹង)' : 'ពង្រាង', isDark),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),

          // Transactions List
          Expanded(
            child: sessionsAsync.when(
              data: (sessions) {
                var filtered = sessions;

                if (_searchQuery.isNotEmpty) {
                  filtered = filtered.where((s) {
                    final name = (s.customerName ?? 'អតិថិជនទូទៅ').toLowerCase();
                    return name.contains(_searchQuery);
                  }).toList();
                }

                if (_selectedStatus != 'all') {
                  filtered = filtered.where((s) => s.status == _selectedStatus).toList();
                }

                if (filtered.isEmpty && !showActiveDraft) {
                  return const EmptyState(
                    title: 'មិនមានប្រវត្តិប្រតិបត្តិការទេ',
                    description: 'រាល់ការកត់ត្រាថ្លឹងស្រូវនឹងត្រូវបានបង្ហាញនៅទីនេះ',
                    icon: Icons.history,
                  );
                }

                final totalItems = filtered.length + (showActiveDraft ? 1 : 0);

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: totalItems,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (showActiveDraft && index == 0) {
                      return _buildActiveDraftCard(context, ref, activeWeighing);
                    }
                    final sessionIndex = showActiveDraft ? index - 1 : index;
                    final session = filtered[sessionIndex];
                    return _buildSessionCard(context, ref, session);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('កំហុស: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label, bool isDark) {
    final isSelected = _selectedStatus == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedStatus = value),
      selectedColor: isDark ? AppColors.brandGreen : AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : (isDark ? AppColors.textOnDarkSecondary : AppColors.textPrimary),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surfaceVariant,
      side: BorderSide(
        color: isSelected
            ? (isDark ? AppColors.brandGreen : AppColors.primary)
            : (isDark ? AppColors.darkBorder : AppColors.border),
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, WidgetRef ref, WeighingSessionModel session) {
    final repo = ref.watch(weighingRepositoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder(
      future: repo.calculateSessionSummary(session.id),
      builder: (context, snapshot) {
        final summary = snapshot.data;
        final bags = summary?.totalBags ?? 0;
        final weight = summary?.grossWeightKg.toStringAsFixed(1) ?? '0.0';
        final amount = summary != null ? CurrencyFormatter.formatKhr(summary.finalAmountKhr) : '0 ៛';
        final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(session.date);

        return Card(
          margin: EdgeInsets.zero,
          color: isDark ? AppColors.darkSurface : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
            side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
          ),
          elevation: 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
            onTap: () {
              context.push('/session-detail/${session.id}');
            },
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          session.customerName ?? 'អតិថិជនទូទៅ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      _buildStatusBadge(session.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        dateStr,
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      if (session.riceTypeName != null) ...[
                        const SizedBox(width: 12),
                        const Icon(Icons.grass, size: 14, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          session.riceTypeName!,
                          style: const TextStyle(fontSize: 12, color: AppColors.primary),
                        ),
                      ],
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ចំនួនបាវ & ទម្ងន់',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          Text(
                            '$bags បាវ | $weight kg',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'ប្រាក់សរុប',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          Text(
                            amount,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (session.status == 'draft') ...[
                        // Resume draft button
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD97706),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.dialpad, size: 14),
                          label: const Text('បន្តថ្លឹង', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          onPressed: () => _resumeSavedDraft(context, ref, session),
                        ),
                        const SizedBox(width: 4),
                      ] else ...[
                        // Excel Export Button
                        TextButton.icon(
                          icon: const Icon(Icons.table_view_outlined, size: 16, color: Color(0xFF15803D)),
                          label: const Text('Excel', style: TextStyle(fontSize: 12, color: Color(0xFF15803D))),
                          onPressed: () async {
                            if (summary == null) return;
                            final bags = await repo.getBagsBySession(session.id);
                            await ExcelExportService.shareSessionExcel(
                              session: session,
                              bags: bags,
                              summary: summary,
                            );
                          },
                        ),
                        const SizedBox(width: 4),
                        // Receipt Button
                        TextButton.icon(
                          icon: const Icon(Icons.print_outlined, size: 16),
                          label: const Text('បង្កាន់ដៃ', style: TextStyle(fontSize: 12)),
                          onPressed: () {
                            context.push('/receipt/${session.id}');
                          },
                        ),
                        const SizedBox(width: 4),
                      ],
                      // Delete Button
                      TextButton.icon(
                        icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.error),
                        label: const Text('លុប', style: TextStyle(fontSize: 12, color: AppColors.error)),
                        onPressed: () async {
                          final confirm = await ConfirmDialog.show(
                            context: context,
                            title: 'លុបប្រតិបត្តិការ',
                            message: 'តើអ្នកប្រាកដជាចង់លុបប្រតិបត្តិការនេះមែនទេ?',
                            confirmText: 'លុប',
                            isDanger: true,
                          );
                          if (confirm) {
                            await repo.deleteSession(session.id);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Active ongoing draft card (ចំនួនដែលពុងបូកលូវៗតែមិនទានបានបញ្ចប់)
  Widget _buildActiveDraftCard(BuildContext context, WidgetRef ref, WeighingSessionState activeSession) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bags = activeSession.bags.length;
    final weight = activeSession.calculation.grossWeight.toStringAsFixed(1);
    final amount = CurrencyFormatter.formatKhr(activeSession.calculation.finalAmount);
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(activeSession.date);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1917) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(
          color: isDark ? const Color(0xFFF59E0B) : const Color(0xFFFBBF24),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.2 : 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        onTap: () {
          context.go('/weighing');
        },
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit_note,
                            size: 18,
                            color: Color(0xFFD97706),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            activeSession.customerName ?? 'អតិថិជនទូទៅ (កំពុងថ្លឹង)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.fiber_manual_record, size: 10, color: Color(0xFFD97706)),
                        SizedBox(width: 4),
                        Text(
                          'កំពុងថ្លឹងបូក (ពង្រាង)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD97706),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 14, color: Color(0xFFD97706)),
                  const SizedBox(width: 4),
                  Text(
                    'កត់ត្រាចុងក្រោយ: $dateStr',
                    style: const TextStyle(fontSize: 12, color: Color(0xFFD97706)),
                  ),
                  if (activeSession.riceTypeName != null) ...[
                    const SizedBox(width: 12),
                    const Icon(Icons.grass, size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      activeSession.riceTypeName!,
                      style: const TextStyle(fontSize: 12, color: AppColors.primary),
                    ),
                  ],
                ],
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ចំនួនបាវ & ទម្ងន់កំពុងថ្លឹង',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        '$bags បាវ | $weight kg',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'ប្រាក់សរុបបណ្តោះអាសន្ន',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        amount,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD97706),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Clear / Discard Draft Button
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.error),
                    label: const Text('សម្អាតពង្រាង', style: TextStyle(fontSize: 12, color: AppColors.error)),
                    onPressed: () async {
                      final confirm = await ConfirmDialog.show(
                        context: context,
                        title: 'សម្អាតពង្រាង',
                        message: 'តើអ្នកប្រាកដជាចង់សម្អាតទិន្នន័យពង្រាងកំពុងថ្លឹងនេះចេញមែនទេ? ទិន្នន័យ $bags បាវ នឹងត្រូវបាត់បង់។',
                        confirmText: 'សម្អាត',
                        isDanger: true,
                      );
                      if (confirm) {
                        ref.read(weighingControllerProvider.notifier).resetSession();
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  // Continue Weighing Button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.dialpad, size: 16),
                    label: const Text('បន្តថ្លឹងស្រូវ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      context.go('/weighing');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Resume a draft session saved in database into active weighing state
  Future<void> _resumeSavedDraft(BuildContext context, WidgetRef ref, WeighingSessionModel session) async {
    final repo = ref.read(weighingRepositoryProvider);
    final bags = await repo.getBagsBySession(session.id);
    ref.read(weighingControllerProvider.notifier).loadSession(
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
      additionalCharges: session.additionalCharges,
      discount: session.discount,
      amountPaid: session.amountPaid,
      exchangeRateUsd: session.exchangeRateUsd,
      notes: session.notes ?? '',
      status: SessionStatus.draft,
    );
    if (context.mounted) {
      context.go('/weighing');
    }
  }

  Widget _buildStatusBadge(String status) {
    final isCompleted = status == 'completed';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isCompleted ? AppColors.statusPaidBackground : AppColors.statusPartialBackground,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isCompleted ? 'បានបញ្ចប់' : 'ពង្រាង',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isCompleted ? AppColors.statusPaid : AppColors.statusPartial,
        ),
      ),
    );
  }
}

