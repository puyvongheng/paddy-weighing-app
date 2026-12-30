import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/theme_mode_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_small_icon.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../settings/domain/currency_settings_provider.dart';
import '../../domain/weighing_controller.dart';
import '../../domain/weighing_providers.dart';
import '../widgets/bag_weight_chart_panel.dart';
import '../widgets/bag_weight_table.dart';
import 'edit_bag_weight_dialog.dart';
import 'save_session_dialog.dart';

/// Full-Screen Table View for Rice Bag Weighing Records (តារាងកត់ត្រាស្រូវ ពេញអេក្រង់)
/// Provides edge-to-edge full width and 100% full height display for managing weighed bags.
/// Supports descending (newest on top) and ascending sorting.
class WeighingTableScreen extends ConsumerStatefulWidget {
  const WeighingTableScreen({super.key});

  @override
  ConsumerState<WeighingTableScreen> createState() => _WeighingTableScreenState();
}

class _WeighingTableScreenState extends ConsumerState<WeighingTableScreen> {
  // Default to sorting by bagNumber descending (newest weighed bag #N appears at the top)
  BagSortField _sortField = BagSortField.bagNumber;
  bool _isDescending = true;
  bool _showChart = false;

  @override
  void initState() {
    super.initState();
    // Ensure standard default rice price (1200 KHR) is set so total amount is calculated immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final state = ref.read(weighingControllerProvider);
        if (state.pricePerKg <= 0) {
          ref.read(weighingControllerProvider.notifier).setPricePerKg(AppConstants.defaultRicePriceKhr);
        }
      }
    });
  }

  void _showAddBagDialog() {
    final textController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
        ),
        title: Row(
          children: [
            const Icon(Icons.add_circle_outline, color: AppColors.brandGreen, size: 24),
            const SizedBox(width: 8),
            Text(
              'បន្ថែមទម្ងន់បាវថ្មី',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                suffixText: 'kg',
                hintText: '0.0',
                filled: true,
                fillColor: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('បោះបង់'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(80, 40),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final w = double.tryParse(textController.text.trim());
              if (w != null && w > 0) {
                ref.read(weighingControllerProvider.notifier).addBagWeight(w);
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('បញ្ចូល'),
          ),
        ],
      ),
    );
  }

  void _showEditPriceDialog() {
    final state = ref.read(weighingControllerProvider);
    final currentPrice = state.pricePerKg > 0 ? state.pricePerKg : AppConstants.defaultRicePriceKhr;
    final textController = TextEditingController(text: '$currentPrice');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencySettings = ref.read(currencySettingsProvider);
    const presets = [1000, 1100, 1150, 1200, 1250, 1300, 1350, 1400, 1500];

    showDialog(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final enteredPrice = int.tryParse(textController.text.trim()) ?? 0;
          final netWeight = state.calculation.netWeight > 0
              ? state.calculation.netWeight
              : state.calculation.grossWeight;
          final previewGross = (netWeight * enteredPrice).round();
          final previewTotal = previewGross + state.additionalCharges - state.discount;

          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.brandGreen.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.price_change, color: AppColors.brandGreen, size: 22),
                ),
                const SizedBox(width: 8),
                Text(
                  'កែតម្លៃស្រូវ (គិតប្រាក់ភ្លាមៗ)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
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
                  const Text(
                    'បញ្ចូលតម្លៃក្នុង 1 kg ដើម្បីគណនាទឹកប្រាក់លក់ស្រូវជាក់ស្តែង:',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: textController,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.sell_outlined, color: AppColors.primary),
                      suffixText: '៛/kg',
                      suffixStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      hintText: '1200',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                  const SizedBox(height: 12),
                  const Text('តម្លៃពេញនិយម (ចុចរើសភ្លាមៗ):', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: presets.map((p) {
                      final isSelected = textController.text == p.toString();
                      return ChoiceChip(
                        label: Text('$p ៛'),
                        selected: isSelected,
                        selectedColor: AppColors.brandGreen.withValues(alpha: 0.25),
                        labelStyle: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected
                              ? (isDark ? const Color(0xFF4ADE80) : AppColors.brandGreen)
                              : (isDark ? Colors.white70 : AppColors.textPrimary),
                        ),
                        onSelected: (val) {
                          if (val) {
                            setDialogState(() {
                              textController.text = p.toString();
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Live Calculation Preview Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (isDark ? AppColors.brandGreen : const Color(0xFF15803D)).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('ទម្ងន់ស្រូវសរុប:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            Text(
                              '${netWeight.toStringAsFixed(1)} kg',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('តម្លៃក្នុង 1 kg:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            Text(
                              '$enteredPrice ៛/kg',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const Divider(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'ទឹកប្រាក់លក់បានសរុប:',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            Flexible(
                              child: Text(
                                currencySettings.formatKhrAmount(previewTotal, customRate: state.exchangeRateUsd),
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.brandGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('បោះបង់'),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.check, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                onPressed: () {
                  final price = int.tryParse(textController.text.trim());
                  if (price != null && price > 0) {
                    ref.read(weighingControllerProvider.notifier).setPricePerKg(price);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'បានកំណត់តម្លៃ ${CurrencyFormatter.formatKhr(price)}/kg! ទឹកប្រាក់សរុប: ${currencySettings.formatKhrAmount((netWeight * price).round(), customRate: state.exchangeRateUsd)}',
                        ),
                        backgroundColor: AppColors.primary,
                        duration: const Duration(milliseconds: 1800),
                      ),
                    );
                  }
                },
                label: const Text('យល់ព្រម & គណនា'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _sortBy(BagSortField field) {
    setState(() {
      if (_sortField == field) {
        _isDescending = !_isDescending;
      } else {
        _sortField = field;
        _isDescending = true;
      }
    });
    final bagCount = ref.read(weighingControllerProvider).bags.length;
    final message = _sortField == BagSortField.bagNumber
        ? (_isDescending
            ? '⬇️ បានតម្រៀប: បាវថ្មីបំផុតនៅខាងលើ (#$bagCount → #1)'
            : '⬆️ បានតម្រៀប: បាវដំបូងនៅខាងលើ (#1 → #$bagCount)')
        : (_isDescending
            ? '⬇️ បានតម្រៀបទម្ងន់: ធ្ងន់បំផុតនៅខាងលើ (kg ↓)'
            : '⬆️ បានតម្រៀបទម្ងន់: ស្រាលបំផុតនៅខាងលើ (kg ↑)');
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
        duration: const Duration(milliseconds: 1400),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleSort() => _sortBy(BagSortField.bagNumber);

  List<BagWeightEntry> _getSortedBags(List<BagWeightEntry> bags) {
    final sorted = List<BagWeightEntry>.from(bags);
    sorted.sort((a, b) {
      final cmp = _sortField == BagSortField.bagNumber
          ? a.bagNumber.compareTo(b.bagNumber)
          : a.weightKg.compareTo(b.weightKg);
      return _isDescending ? -cmp : cmp;
    });
    return sorted;
  }

  Widget _buildControlStrip({
    required bool isDark,
    required bool isWide,
    required int bagCount,
  }) {
    final activeColor = isDark ? const Color(0xFF4ADE80) : AppColors.primary;
    final isNumber = _sortField == BagSortField.bagNumber;
    final isWeight = _sortField == BagSortField.weight;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141418) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _buildSortChip(
            label: isNumber
                ? 'លេខបាវ ${_isDescending ? "↓" : "↑"}'
                : 'លេខបាវ',
            icon: Icons.format_list_numbered_rounded,
            selected: isNumber,
            activeColor: activeColor,
            isDark: isDark,
            onTap: () => _sortBy(BagSortField.bagNumber),
          ),
          _buildSortChip(
            label: isWeight
                ? 'ទម្ងន់ kg (${_isDescending ? "ធ្ងន់↓" : "ស្រាល↑"})'
                : 'ទម្ងន់ kg',
            icon: Icons.monitor_weight_outlined,
            selected: isWeight,
            activeColor: activeColor,
            isDark: isDark,
            onTap: () => _sortBy(BagSortField.weight),
          ),
          if (!isWide && bagCount > 0)
            _buildSortChip(
              label: _showChart ? 'បិទក្រាហ្វិក' : 'ក្រាហ្វិក',
              icon: Icons.bar_chart_rounded,
              selected: _showChart,
              activeColor: const Color(0xFF0284C7),
              isDark: isDark,
              onTap: () => setState(() => _showChart = !_showChart),
            ),
        ],
      ),
    );
  }

  Widget _buildSortChip({
    required String label,
    required IconData icon,
    required bool selected,
    required Color activeColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: isDark ? 0.22 : 0.12)
              : (isDark ? const Color(0xFF1F1F23) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? activeColor.withValues(alpha: 0.6)
                : (isDark ? const Color(0xFF2E2E32) : const Color(0xFFCBD5E1)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? activeColor
                  : (isDark ? Colors.grey.shade400 : AppColors.textSecondary),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected
                    ? activeColor
                    : (isDark ? Colors.grey.shade300 : AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(weighingControllerProvider);
    final calc = state.calculation;
    final currencySettings = ref.watch(currencySettingsProvider);
    final controller = ref.read(weighingControllerProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final displayedBags = _getSortedBags(state.bags);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F0F11) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF000000) : const Color(0xFF15803D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
          tooltip: 'ត្រឡប់ទៅផ្ទាំងចុចលេខ',
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            const AppSmallIcon(
              assetPath: AppAssets.scale,
              size: 26,
              fallbackIcon: Icons.table_chart_outlined,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InkWell(
                onTap: _showEditPriceDialog,
                borderRadius: BorderRadius.circular(6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'តារាងកត់ត្រាស្រូវ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'សរុប: ${calc.totalBags} បាវ | ${calc.grossWeight.toStringAsFixed(1)} kg | ${currencySettings.formatKhrAmount(calc.finalAmount, customRate: state.exchangeRateUsd)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF86EFAC),
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Sort Toggle Button (Arrow Up / Down)
          IconButton(
            icon: Icon(
              _isDescending ? Icons.arrow_downward : Icons.arrow_upward,
              color: Colors.white,
              size: 20,
            ),
            tooltip: _isDescending
                ? 'តម្រៀប: ថ្មីទៅចាស់ (#${calc.totalBags} → #1)'
                : 'តម្រៀប: ចាស់ទៅថ្មី (#1 → #${calc.totalBags})',
            onPressed: _toggleSort,
          ),
          // Quick Price Button
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: InkWell(
              onTap: _showEditPriceDialog,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white38),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sell_outlined, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${state.pricePerKg > 0 ? state.pricePerKg : 1200}៛',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          // Quick Add Bag button
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: InkWell(
              onTap: _showAddBagDialog,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF166534),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF4ADE80).withValues(alpha: 0.6)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'បន្ថែមបាវ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          // Dark Mode Toggle
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode_outlined,
              color: Colors.white,
              size: 22,
            ),
            tooltip: isDark ? 'របៀបពន្លឺ' : 'របៀបងងឹត',
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 720;

            final tableWidget = BagWeightTable(
              bags: displayedBags,
              isExpanded: true,
              isFullScreen: true,
              sortField: _sortField,
              isDescending: _isDescending,
              onSortToggle: _toggleSort,
              onSortWeightToggle: () => _sortBy(BagSortField.weight),
              onEditBag: (displayIndex, currentWeight) async {
                final bag = displayedBags[displayIndex];
                final realIndex = state.bags.indexWhere((b) => b.bagNumber == bag.bagNumber);
                if (realIndex == -1) return;
                final newWeight = await EditBagWeightDialog.show(
                  context: context,
                  bagNumber: bag.bagNumber,
                  currentWeight: currentWeight,
                );
                if (newWeight != null) {
                  controller.editBagWeight(realIndex, newWeight);
                }
              },
              onDeleteBag: (displayIndex) async {
                final bag = displayedBags[displayIndex];
                final realIndex = state.bags.indexWhere((b) => b.bagNumber == bag.bagNumber);
                if (realIndex == -1) return;
                final confirm = await ConfirmDialog.show(
                  context: context,
                  title: 'លុបទិន្នន័យបាវ',
                  message: 'តើអ្នកពិតជាចង់លុបបាវទី #${bag.bagNumber} (${bag.weightKg} kg) ឬទេ?',
                  confirmText: 'លុប',
                  isDanger: true,
                );
                if (confirm) {
                  controller.removeBagWeight(realIndex);
                }
              },
            );

            return Column(
              children: [
                if (state.bags.isNotEmpty)
                  _buildControlStrip(
                    isDark: isDark,
                    isWide: isWide,
                    bagCount: state.bags.length,
                  ),

                // 1. Edge-to-edge Responsive Table & Chart Graphics area
                Expanded(
                  child: state.bags.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const AppSmallIcon(
                                  assetPath: AppAssets.scale,
                                  size: 64,
                                  fallbackIcon: Icons.scale,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'មិនទាន់មានទិន្នន័យថ្លឹងនៅឡើយទេ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.grey.shade300 : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'សូមបញ្ចូលទម្ងន់បាវពីផ្ទាំងចុចលេខ ឬចុចប៊ូតុងខាងក្រោមដើម្បីបន្ថែម',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark ? Colors.grey.shade400 : AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.add, size: 20),
                                  label: const Text('បន្ថែមបាវដំបូង'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: _showAddBagDialog,
                                ),
                              ],
                            ),
                          ),
                        )
                      : isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(flex: 6, child: tableWidget),
                                Expanded(
                                  flex: 4,
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: BagWeightChartPanel(
                                      bags: state.bags,
                                      height: 230,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeInOut,
                                  child: _showChart
                                      ? BagWeightChartPanel(
                                          bags: state.bags,
                                          height: 165,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                Expanded(child: tableWidget),
                              ],
                            ),
                ),

            // 2. Compact Bottom Summary & Actions Bar pinned strictly at the bottom
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF141416) : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: isDark ? const Color(0xFF28282A) : AppColors.border,
                    width: 1,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Interactive Rice Price bar (Tappable to edit price per kg)
                  InkWell(
                    onTap: _showEditPriceDialog,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.brandGreen : const Color(0xFF15803D)).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: (isDark ? AppColors.brandGreen : const Color(0xFF15803D)).withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.sell_outlined,
                                  size: 14,
                                  color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'តម្លៃស្រូវ: ${state.pricePerKg > 0 ? CurrencyFormatter.formatKhr(state.pricePerKg) : "1,200៛"}/kg',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: (isDark ? AppColors.brandGreen : AppColors.primary).withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'កែតម្លៃ ✏️',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? const Color(0xFF4ADE80) : AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(Icons.arrow_forward_ios, size: 10, color: isDark ? Colors.white54 : AppColors.textSecondary),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // KPI Summary Row (Wrapped in Expanded & FittedBox to prevent any overflow)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1C1C1F) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildSummaryItem(
                            label: 'ចំនួនបាវ',
                            value: '${calc.totalBags} បាវ',
                            isDark: isDark,
                            valueColor: isDark ? const Color(0xFF4ADE80) : AppColors.brandGreen,
                          ),
                        ),
                        _buildVerticalDivider(isDark),
                        Expanded(
                          child: _buildSummaryItem(
                            label: 'ទម្ងន់សរុប',
                            value: '${calc.grossWeight.toStringAsFixed(1)} kg',
                            isDark: isDark,
                          ),
                        ),
                        _buildVerticalDivider(isDark),
                        Expanded(
                          child: _buildSummaryItem(
                            label: 'ទម្ងន់ទូទាត់',
                            value: '${calc.netWeight.toStringAsFixed(1)} kg',
                            isDark: isDark,
                          ),
                        ),
                        _buildVerticalDivider(isDark),
                        Expanded(
                          child: InkWell(
                            onTap: _showEditPriceDialog,
                            borderRadius: BorderRadius.circular(6),
                            child: _buildSummaryItem(
                              label: 'ទឹកប្រាក់ ✏️',
                              value: currencySettings.formatKhrAmount(calc.finalAmount, customRate: state.exchangeRateUsd),
                              isDark: isDark,
                              valueColor: isDark ? const Color(0xFF4ADE80) : AppColors.brandGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Actions Row
                  Row(
                    children: [
                      // Clear Session
                      SizedBox(
                        width: 95,
                        height: 42,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? Colors.white70 : AppColors.textSecondary,
                            side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () async {
                            if (state.bags.isEmpty) return;
                            final confirm = await ConfirmDialog.show(
                              context: context,
                              title: 'សម្អាតទិន្នន័យទាំងអស់',
                              message: 'តើអ្នកប្រាកដជាចង់សម្អាតទិន្នន័យបាវទាំងអស់ (${state.bags.length} បាវ) មែនទេ?',
                              confirmText: 'សម្អាត',
                              isDanger: true,
                            );
                            if (confirm) {
                              controller.resetSession();
                              if (context.mounted) Navigator.of(context).pop();
                            }
                          },
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.refresh, size: 16),
                                SizedBox(width: 4),
                                Text('សម្អាត', style: TextStyle(fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Save to Transactions Button
                      Expanded(
                        child: SizedBox(
                          height: 42,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandGreen,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () async {
                              final savedId = await SaveSessionDialog.show(context: context, ref: ref);
                              if (savedId != null && context.mounted) {
                                Navigator.of(context).pop();
                              }
                            },
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.check_circle_outline, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    'រក្សាទុកប្រតិបត្តិការ (${calc.totalBags} បាវ)',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryItem({
    required String label,
    required String value,
    required bool isDark,
    Color? valueColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.grey.shade400 : AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: valueColor ?? (isDark ? Colors.white : AppColors.textPrimary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider(bool isDark) {
    return Container(
      width: 1,
      height: 20,
      color: isDark ? const Color(0xFF38383B) : Colors.grey.shade300,
    );
  }
}
