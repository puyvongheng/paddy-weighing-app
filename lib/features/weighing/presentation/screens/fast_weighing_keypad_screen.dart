import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/app_small_icon.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../app/theme/theme_mode_provider.dart';
import '../../domain/weighing_providers.dart';
import '../../../settings/domain/keypad_layout.dart';
import '../../../settings/domain/keypad_layout_provider.dart';
import '../../../settings/domain/currency_settings.dart';
import '../../../settings/domain/currency_settings_provider.dart';
import '../../../settings/domain/feedback_settings_provider.dart';
import 'weighing_table_screen.dart';
import 'save_session_dialog.dart';

/// The dedicated fast numeric keypad weighing screen matching the POS design mockup.
class FastWeighingKeypadScreen extends ConsumerStatefulWidget {
  const FastWeighingKeypadScreen({super.key});

  @override
  ConsumerState<FastWeighingKeypadScreen> createState() =>
      _FastWeighingKeypadScreenState();
}

class _FastWeighingKeypadScreenState
    extends ConsumerState<FastWeighingKeypadScreen> {
  final TextEditingController _systemKeyboardController =
      TextEditingController();
  final FocusNode _systemKeyboardFocusNode = FocusNode();

  @override
  void dispose() {
    _systemKeyboardController.dispose();
    _systemKeyboardFocusNode.dispose();
    super.dispose();
  }

  void _onKeyPress(String val) {
    ref.read(feedbackSettingsProvider.notifier).playTap();
    ref.read(weighingControllerProvider.notifier).appendInput(val);
  }

  void _onBackspace() {
    ref.read(feedbackSettingsProvider.notifier).playTap();
    ref.read(weighingControllerProvider.notifier).backspaceInput();
  }

  void _onClear() {
    ref.read(feedbackSettingsProvider.notifier).playClear();
    ref.read(weighingControllerProvider.notifier).clearInput();
  }

  void _onSubmit() {
    final state = ref.read(weighingControllerProvider);
    final inputWeight = state.currentInputWeight;

    if (inputWeight <= 0) {
      ref.read(feedbackSettingsProvider.notifier).playError();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('សូមបញ្ចូលទម្ងន់ធំជាង 0 kg'),
          backgroundColor: AppColors.error,
          duration: Duration(milliseconds: 1500),
        ),
      );
      return;
    }

    ref.read(feedbackSettingsProvider.notifier).playSuccess();
    final currentBagNum = state.nextBagNumber;
    final success =
        ref.read(weighingControllerProvider.notifier).submitCurrentInput();

    if (success) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '✅ បានកត់បាវទី #$currentBagNum : ${inputWeight.toStringAsFixed(1)} kg រួចរាល់!'),
          backgroundColor: AppColors.primary,
          duration: const Duration(milliseconds: 1200),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _submitSystemKeyboard() {
    final weight =
        double.tryParse(_systemKeyboardController.text.trim()) ?? 0.0;
    if (weight <= 0) {
      ref.read(feedbackSettingsProvider.notifier).playError();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('សូមបញ្ចូលទម្ងន់ធំជាង 0 kg'),
          backgroundColor: AppColors.error,
          duration: Duration(milliseconds: 1500),
        ),
      );
      return;
    }

    ref.read(feedbackSettingsProvider.notifier).playSuccess();
    final currentBagNum = ref.read(weighingControllerProvider).nextBagNumber;
    ref.read(weighingControllerProvider.notifier).addBagWeight(weight);
    _systemKeyboardController.clear();
    _systemKeyboardFocusNode.requestFocus();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '✅ បានកត់បាវទី #$currentBagNum : ${weight.toStringAsFixed(1)} kg រួចរាល់!'),
        backgroundColor: AppColors.primary,
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openBagTableSheet(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => const WeighingTableScreen(),
      ),
    );
  }

  Future<void> _showSaveSessionDialog() async {
    await SaveSessionDialog.show(context: context, ref: ref);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(weighingControllerProvider);
    final calc = state.calculation;
    final keypadLayout = ref.watch(keypadLayoutProvider);
    final currencySettings = ref.watch(currencySettingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF000000) : const Color(0xFFF1F5F9),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          color: isDark ? const Color(0xFF000000) : const Color(0xFF15803D),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/');
                      }
                    },
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'បញ្ចូលទម្ងន់ស្រូវ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'កត់ត្រាទម្ងន់ស្រូវប្រចាំថ្ងៃ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : Colors.white.withValues(alpha: 0.85),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Table Button in AppBar
                  IconButton(
                    icon: const Icon(Icons.table_chart_outlined,
                        color: Colors.white, size: 22),
                    tooltip: 'តារាងស្រូវ',
                    onPressed: () => _openBagTableSheet(context),
                  ),
                  // Direct Save Session Button in AppBar
                  IconButton(
                    icon: const Icon(Icons.check_circle_outline,
                        color: Color(0xFF4ADE80), size: 24),
                    tooltip: 'បញ្ចប់ & រក្សាទុកប្រតិបត្តិការ',
                    onPressed: () => _showSaveSessionDialog(),
                  ),
                  const SizedBox(width: 4),
                  // Dark Mode / IG Mode Toggle Button (Replaces lightning tag)
                  IconButton(
                    icon: Icon(
                      isDark ? Icons.light_mode : Icons.dark_mode_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                    tooltip: isDark
                        ? 'ប្តូរទៅរបៀបពន្លឺ (Light Mode)'
                        : 'ប្តូរទៅរបៀបងងឹត (Dark/IG Mode)',
                    onPressed: () {
                      ref.read(themeModeProvider.notifier).toggleTheme();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: OrientationBuilder(
          builder: (context, orientation) {
            final isLandscape = orientation == Orientation.landscape;
            if (isLandscape) {
              return _buildLandscapeLayout(
                  state, calc, isDark, keypadLayout, currencySettings);
            }
            return _buildPortraitLayout(
                state, calc, isDark, keypadLayout, currencySettings);
          },
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(dynamic state, dynamic calc, bool isDark,
      KeypadLayout keypadLayout, CurrencySettings currencySettings) {
    return Column(
      children: [
        _buildTopPanel(state, isDark, isLandscape: false),
        _buildTotalPill(calc, isDark,
            isLandscape: false,
            currencySettings: currencySettings,
            exchangeRate: state.exchangeRateUsd),
        const SizedBox(height: 4),
        Expanded(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
            child: _buildKeypadGrid(state, isDark, keypadLayout),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildLandscapeLayout(dynamic state, dynamic calc, bool isDark,
      KeypadLayout keypadLayout, CurrencySettings currencySettings) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left side: Large Bag Number, Large Weight Input, Running Total, & Table Button
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTopPanel(state, isDark, isLandscape: true),
                const SizedBox(height: 6),
                _buildTotalPill(calc, isDark,
                    isLandscape: true,
                    currencySettings: currencySettings,
                    exchangeRate: state.exchangeRateUsd),
              ],
            ),
          ),
        ),

        // Right side: Tactile 4x4 Keypad Grid or System Keyboard Input
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 12, 6),
            child: _buildKeypadGrid(state, isDark, keypadLayout),
          ),
        ),
      ],
    );
  }

  Widget _buildSystemKeyboardInput(dynamic state, bool isDark) {
    final recentBags = state.bags.reversed.take(4).toList();
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF09090B) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'បញ្ចូលទម្ងន់ដោយក្តារចុចទូរស័ព្ទ (បាវទី #${state.nextBagNumber})',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isDark ? const Color(0xFF4ADE80) : AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _systemKeyboardController,
              focusNode: _systemKeyboardFocusNode,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              autofocus: true,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: '0.0',
                suffixText: 'kg',
                suffixStyle: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFF4ADE80) : AppColors.primary,
                ),
                filled: true,
                fillColor:
                    isDark ? const Color(0xFF18181B) : const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF27272A)
                          : const Color(0xFFCBD5E1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.brandGreen, width: 2),
                ),
              ),
              onSubmitted: (_) => _submitSystemKeyboard(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.clear, size: 18),
                    label: const Text('សម្អាត'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          isDark ? Colors.white70 : AppColors.textSecondary,
                      side: BorderSide(
                          color:
                              isDark ? AppColors.darkBorder : AppColors.border),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      ref.read(feedbackSettingsProvider.notifier).playClear();
                      _systemKeyboardController.clear();
                      _systemKeyboardFocusNode.requestFocus();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_rounded, size: 22),
                      label: Text(
                        'បញ្ចូល (សរុប ${state.nextBagNumber} បាវ)',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _submitSystemKeyboard,
                    ),
                  ),
                ),
              ],
            ),
            if (recentBags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Divider(
                  height: 1,
                  color: isDark
                      ? const Color(0xFF27272A)
                      : const Color(0xFFE2E8F0)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: recentBags.map<Widget>((b) {
                  return Chip(
                    label: Text(
                      '#${b.bagNumber}: ${b.weightKg.toStringAsFixed(1)} kg',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: isDark
                        ? const Color(0xFF18181B)
                        : const Color(0xFFF0FDF4),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTopPanel(dynamic state, bool isDark,
      {required bool isLandscape}) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: isLandscape ? 0 : 12,
        vertical: isLandscape ? 2 : 6,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isLandscape ? 10 : 14,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF09090B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left side: Bag icon & Big Bag Number
          Expanded(
            flex: 4,
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(isLandscape ? 6 : 8),
                  decoration: BoxDecoration(
                    color:
                        (isDark ? const Color(0xFF22C55E) : AppColors.primary)
                            .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: AppSmallIcon(
                    assetPath: AppAssets.riceBag,
                    size: isLandscape ? 28 : 32,
                    fallbackIcon: Icons.shopping_bag_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'លេខបាវ',
                          style: TextStyle(
                            fontSize: isLandscape ? 12 : 13,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '#${state.nextBagNumber}',
                          style: TextStyle(
                            fontSize: isLandscape ? 38 : 44,
                            fontWeight: FontWeight.w900,
                            color: isDark
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFF15803D),
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Vertical divider
          Container(
            height: isLandscape ? 46 : 54,
            width: 1.5,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            color: isDark ? const Color(0xFF28282A) : const Color(0xFFE2E8F0),
          ),

          // Right side: Weight input (e.g. 22 kg / 50.0 kg)
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppSmallIcon(
                      assetPath: AppAssets.scale,
                      size: isLandscape ? 14 : 16,
                      fallbackIcon: Icons.scale_outlined,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'បញ្ចូលទម្ងន់ (គីឡូ)',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isLandscape ? 12 : 13,
                          color: isDark
                              ? const Color(0xFF94A3B8)
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                SizedBox(
                  height: isLandscape ? 54 : 64,
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          state.currentInput,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: isLandscape ? 50 : 60,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                            letterSpacing: -1,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'kg',
                          style: TextStyle(
                            fontSize: isLandscape ? 18 : 22,
                            fontWeight: FontWeight.bold,
                            color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalPill(dynamic calc, bool isDark,
      {required bool isLandscape,
      CurrencySettings? currencySettings,
      double? exchangeRate}) {
    final totalText = currencySettings != null
        ? currencySettings.formatKhrAmount(calc.finalAmount,
            customRate: exchangeRate)
        : CurrencyFormatter.formatKhr(calc.finalAmount);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openBagTableSheet(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: EdgeInsets.symmetric(
            horizontal: isLandscape ? 0 : 12,
            vertical: 4,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF064E3B).withValues(alpha: 0.4)
                : const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF059669) : const Color(0xFF86EFAC),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF16A34A)
                    .withValues(alpha: isDark ? 0.04 : 0.08),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const AppSmallIcon(
                assetPath: AppAssets.riceBag,
                size: 18,
                fallbackIcon: Icons.shopping_bag_outlined,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'សរុប: ${calc.totalBags} បាវ | ${calc.grossWeight.toStringAsFixed(1)} kg${calc.finalAmount > 0 ? ' | $totalText' : ''}',
                    style: TextStyle(
                      fontSize: isLandscape ? 11 : 13,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFF166534),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF16A34A) : AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.table_rows_outlined,
                        color: Colors.white, size: 12),
                    SizedBox(width: 2),
                    Text(
                      'តារាង',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.white, size: 12),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Direct Save Button on Total Pill
              InkWell(
                onTap: () => _showSaveSessionDialog(),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.brandGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, color: Colors.white, size: 13),
                      SizedBox(width: 4),
                      Text(
                        'រក្សាទុក',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadGrid(
      dynamic state, bool isDark, KeypadLayout keypadLayout) {
    if (keypadLayout == KeypadLayout.systemKeyboard) {
      return _buildSystemKeyboardInput(state, isDark);
    }

    final isPhoneLayout = keypadLayout == KeypadLayout.phone;
    final row1Keys = isPhoneLayout ? ['1', '2', '3'] : ['7', '8', '9'];
    final row2Keys = ['4', '5', '6'];
    final row3Keys = isPhoneLayout ? ['7', '8', '9'] : ['1', '2', '3'];
    final row4Keys = ['0', '00', '.'];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left 3 columns: Digits (dynamically configured as Calculator 7-8-9 or Phone 1-2-3)
        Expanded(
          flex: 3,
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: row1Keys.map((k) => _buildKey(k, isDark)).toList(),
                ),
              ),
              Expanded(
                child: Row(
                  children: row2Keys.map((k) => _buildKey(k, isDark)).toList(),
                ),
              ),
              Expanded(
                child: Row(
                  children: row3Keys.map((k) => _buildKey(k, isDark)).toList(),
                ),
              ),
              Expanded(
                child: Row(
                  children: row4Keys.map((k) => _buildKey(k, isDark)).toList(),
                ),
              ),
            ],
          ),
        ),

        // Right column: Backspace [⌫], Clear [C], and Tall Green Enter [✔ បញ្ចូល]
        Expanded(
          flex: 1,
          child: Column(
            children: [
              // Row 1: Backspace
              Expanded(
                flex: 1,
                child: _buildActionKey(
                  icon: Icons.backspace_outlined,
                  color: isDark
                      ? const Color(0xFF2E1515)
                      : const Color(0xFFFEE2E2),
                  iconColor: isDark
                      ? const Color(0xFFF87171)
                      : const Color(0xFFEF4444),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF4D2020)
                        : const Color(0xFFFECACA),
                    width: 1.2,
                  ),
                  onTap: _onBackspace,
                ),
              ),
              // Row 2: Clear C
              Expanded(
                flex: 1,
                child: _buildActionKey(
                  label: 'C',
                  sublabel: 'សម្អាត',
                  color: isDark
                      ? const Color(0xFF18181B)
                      : const Color(0xFFF1F5F9),
                  textColor: isDark ? Colors.white : AppColors.textPrimary,
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF27272A)
                        : const Color(0xFFE2E8F0),
                    width: 1.2,
                  ),
                  onTap: _onClear,
                ),
              ),
              // Row 3 & 4: Tall Enter Button
              Expanded(
                flex: 2,
                child: Container(
                  margin: const EdgeInsets.all(4),
                  child: Material(
                    color: isDark
                        ? const Color(0xFF15803D)
                        : const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(16),
                    elevation: 2,
                    shadowColor: Colors.black.withValues(alpha: 0.2),
                    child: InkWell(
                      onTap: _onSubmit,
                      borderRadius: BorderRadius.circular(16),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check,
                                color: Colors.white, size: 34),
                            const SizedBox(height: 4),
                            const Text(
                              'បញ្ចូល',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '(សរុប ${state.nextBagNumber} បាវ)',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKey(String label, bool isDark) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        child: Material(
          color: isDark ? const Color(0xFF0F0F12) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          elevation: isDark ? 0 : 1,
          shadowColor: Colors.black.withValues(alpha: 0.08),
          child: InkWell(
            onTap: () => _onKeyPress(label),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF27272A)
                      : const Color(0xFFE2E8F0),
                  width: 1.2,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF09090B),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionKey({
    String? label,
    String? sublabel,
    IconData? icon,
    required Color color,
    Color? textColor,
    Color? iconColor,
    Border? border,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.all(4),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(16),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: border,
            ),
            alignment: Alignment.center,
            child: icon != null
                ? Icon(icon, color: iconColor, size: 26)
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label!,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      if (sublabel != null)
                        Text(
                          sublabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: textColor?.withValues(alpha: 0.8),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
