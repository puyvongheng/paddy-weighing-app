import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../app/theme/theme_mode_provider.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/keypad_layout.dart';
import '../../domain/keypad_layout_provider.dart';
import '../../domain/currency_settings.dart';
import '../../domain/currency_settings_provider.dart';
import '../../domain/feedback_settings_provider.dart';

/// Settings screen for shop profile, defaults, keypad layout, and data management.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final keypadLayout = ref.watch(keypadLayoutProvider);
    final currencySettings = ref.watch(currencySettingsProvider);
    final feedbackSettings = ref.watch(feedbackSettingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF000000) : AppColors.background,
      appBar: AppBar(
        title: const Text('ការកំណត់', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? const Color(0xFF000000) : AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // App Header Card
          Card(
            color: isDark ? AppColors.darkSurface : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/app_icon.png',
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 64,
                        height: 64,
                        color: AppColors.primary.withValues(alpha: 0.15),
                        child: const Icon(Icons.grass, color: AppColors.primary, size: 36),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'កំណែ ${AppConstants.appVersion}',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'កម្មវិធីកត់ត្រាថ្លឹងស្រូវ សម្រាប់កសិករ និងឈ្មួញស្រូវកម្ពុជា',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Shortcuts Section
          _buildSectionTitle('ការគ្រប់គ្រងទិន្នន័យទូទៅ'),
          Card(
            color: isDark ? AppColors.darkSurface : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.grass, color: AppColors.primary),
                  title: const Text('ប្រភេទស្រូវ និងតម្លៃកំណត់', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  subtitle: const Text('កំណត់ប្រភេទពូជស្រូវ និងតម្លៃក្នុង 1 kg', style: TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/rice-types'),
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                ListTile(
                  leading: const Icon(Icons.people_outline, color: AppColors.primary),
                  title: const Text('បញ្ជីអតិថិជន', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  subtitle: const Text('គ្រប់គ្រងព័ត៌មានអតិថិជន និងប្រវត្តិជួញដូរ', style: TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/customers'),
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                ListTile(
                  leading: Icon(Icons.cloud_sync_outlined, color: isDark ? AppColors.brandGreen : AppColors.primary),
                  title: const Text('ការបម្រុងទុក & Cloud (koyframer)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  subtitle: const Text('រក្សាទុកទិន្នន័យក្នុង Folder koyframer និង Cloud Phone', style: TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/backup'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Keypad Layout Section (7-8-9 Calculator vs 1-2-3 Phone)
          _buildSectionTitle('ទម្រង់គ្រាប់ចុចលេខថ្លឹងស្រូវ (Keypad Layout)'),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            color: isDark ? AppColors.darkSurface : Colors.white,
            child: Column(
              children: [
                RadioListTile<KeypadLayout>(
                  value: KeypadLayout.calculator,
                  groupValue: keypadLayout,
                  activeColor: AppColors.primary,
                  title: const Text(
                    'ម៉ាស៊ីនគិតលេខ (7 8 9 / 4 5 6 / 1 2 3)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'ទម្រង់ស្តង់ដារម៉ាស៊ីនគិតលេខ POS (7-8-9 នៅខាងលើ - លំនាំដើម)',
                    style: TextStyle(fontSize: 12),
                  ),
                  secondary: const Icon(Icons.calculate_outlined, color: AppColors.primary),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(keypadLayoutProvider.notifier).setKeypadLayout(val);
                    }
                  },
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                RadioListTile<KeypadLayout>(
                  value: KeypadLayout.phone,
                  groupValue: keypadLayout,
                  activeColor: isDark ? AppColors.brandGreen : AppColors.primary,
                  title: const Text(
                    'ទូរស័ព្ទដៃ / ATM (1 2 3 / 4 5 6 / 7 8 9)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'ទម្រង់លេខទូរស័ព្ទ (1-2-3 នៅខាងលើ ងាយស្រួលចុចសម្រាប់អ្នកមិនទម្លាប់ម៉ាស៊ីនគិតលេខ)',
                    style: TextStyle(fontSize: 12),
                  ),
                  secondary: const Icon(Icons.dialpad, color: AppColors.primary),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(keypadLayoutProvider.notifier).setKeypadLayout(val);
                    }
                  },
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                RadioListTile<KeypadLayout>(
                  value: KeypadLayout.systemKeyboard,
                  groupValue: keypadLayout,
                  activeColor: isDark ? AppColors.brandGreen : AppColors.primary,
                  title: const Text(
                    'ក្តារចុចទូរស័ព្ទផ្ទាល់ (System Keyboard)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'ប្រើក្តារចុចលេខរបស់ទូរស័ព្ទ ដូចពេលចុចកែទម្ងន់ (kg)',
                    style: TextStyle(fontSize: 12),
                  ),
                  secondary: const Icon(Icons.keyboard_alt_outlined, color: AppColors.primary),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(keypadLayoutProvider.notifier).setKeypadLayout(val);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Sound & Vibration Section
          _buildSectionTitle('សំឡេង & រំញ័រ (Sound & Vibration)'),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            color: isDark ? AppColors.darkSurface : Colors.white,
            child: Column(
              children: [
                SwitchListTile(
                  value: feedbackSettings.soundEnabled,
                  activeColor: AppColors.brandGreen,
                  secondary: const Icon(Icons.volume_up_outlined, color: AppColors.primary),
                  title: const Text(
                    'សំឡេងចុច (Sound)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'បើក ឬ បិទសំឡេងពេលចុចលេខ និងកត់បាវ',
                    style: TextStyle(fontSize: 12),
                  ),
                  onChanged: (val) {
                    ref.read(feedbackSettingsProvider.notifier).setSoundEnabled(val);
                  },
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                SwitchListTile(
                  value: feedbackSettings.vibrationEnabled,
                  activeColor: AppColors.brandGreen,
                  secondary: const Icon(Icons.vibration_outlined, color: AppColors.primary),
                  title: const Text(
                    'រំញ័រពេលចុច (Vibration)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'បើក ឬ បិទរំញ័រទូរស័ព្ទពេលចុចប៊ូតុង',
                    style: TextStyle(fontSize: 12),
                  ),
                  onChanged: (val) {
                    ref.read(feedbackSettingsProvider.notifier).setVibrationEnabled(val);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Theme & Appearance Section (Monochrome & 100% AMOLED Dark Mode)
          _buildSectionTitle('រូបរាងកម្មវិធី (Theme / AMOLED Pure Black)'),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            color: isDark ? AppColors.darkSurface : Colors.white,
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  groupValue: themeMode,
                  activeColor: AppColors.primary,
                  title: const Text('របៀបពន្លឺ (Light Mode)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  subtitle: const Text('ផ្ទៃពណ៌ស Monochrome ងាយស្រួលមើលក្រោមពន្លឺថ្ងៃ', style: TextStyle(fontSize: 12)),
                  secondary: const Icon(Icons.light_mode_outlined, color: AppColors.textSecondary),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(themeModeProvider.notifier).setThemeMode(val);
                    }
                  },
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  groupValue: themeMode,
                  activeColor: AppColors.brandGreen,
                  title: const Text('របៀបងងឹត (100% AMOLED Pitch Black)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  subtitle: const Text('ផ្ទៃខ្មៅសុទ្ធ #000000 (Pixels Off) សន្សំសំចៃថ្ម និងការពារភ្នែក', style: TextStyle(fontSize: 12)),
                  secondary: const Icon(Icons.dark_mode, color: AppColors.brandGreen),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(themeModeProvider.notifier).setThemeMode(val);
                    }
                  },
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  groupValue: themeMode,
                  activeColor: AppColors.brandGreen,
                  title: const Text('តាមការកំណត់ទូរស័ព្ទ (System Default)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  subtitle: const Text('ផ្លាស់ប្តូរស្វ័យប្រវត្តិតាមការកំណត់ប្រព័ន្ធទូរស័ព្ទ', style: TextStyle(fontSize: 12)),
                  secondary: const Icon(Icons.settings_system_daydream, color: AppColors.textSecondary),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(themeModeProvider.notifier).setThemeMode(val);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // App Defaults Section
          _buildSectionTitle('តម្លៃលំនាំដើម & រូបិយប័ណ្ណ'),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            color: isDark ? AppColors.darkSurface : Colors.white,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.monetization_on_outlined, color: AppColors.primary),
                  title: const Text('រូបិយប័ណ្ណបង្ហាញ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  subtitle: Text(currencySettings.currency.subtitleKh, style: const TextStyle(fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          currencySettings.currency.labelKh,
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
                    ],
                  ),
                  onTap: () => _showCurrencyDialog(context, ref, currencySettings, isDark),
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                ListTile(
                  leading: const Icon(Icons.currency_exchange, color: AppColors.primary),
                  title: const Text('អត្រាប្តូរប្រាក់ (Exchange Rate)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    '1\$ = ${CurrencyFormatter.formatNumber(currencySettings.exchangeRate.round())} ៛ (ចុចដើម្បីកំណត់)',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (isDark ? AppColors.brandGreen : AppColors.primary).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: (isDark ? AppColors.brandGreen : AppColors.primary).withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          '${CurrencyFormatter.formatNumber(currencySettings.exchangeRate.round())} ៛',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.brandGreen : AppColors.primary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
                    ],
                  ),
                  onTap: () => _showExchangeRateDialog(context, ref, currencySettings, isDark),
                ),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.border),
                const ListTile(
                  leading: Icon(Icons.language_outlined, color: AppColors.primary),
                  title: Text('ភាសា', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  trailing: Text('ភាសាខ្មែរ (Khmer)', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Danger Zone / Reset Section
          _buildSectionTitle('តំបន់គ្រោះថ្នាក់'),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
              side: const BorderSide(color: AppColors.errorLight),
            ),
            color: isDark ? AppColors.darkSurface : Colors.white,
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: AppColors.error),
              title: const Text('សម្អាតទិន្នន័យប្រតិបត្តិការទាំងអស់', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.error)),
              subtitle: const Text('លុបរាល់កំណត់ត្រាថ្លឹងស្រូវ និងចាប់ផ្តើមសារជាថ្មី', style: TextStyle(fontSize: 12)),
              onTap: () async {
                final confirm = await ConfirmDialog.show(
                  context: context,
                  title: 'សម្អាតទិន្នន័យទាំងអស់',
                  message: 'តើអ្នកប្រាកដជាចង់សម្អាតទិន្នន័យទាំងអស់នេះមែនទេ? ទិន្នន័យដែលបានលុបមិនអាចទាញយកមកវិញបានឡើយ។',
                  confirmText: 'សម្អាតទាំងអស់',
                  isDanger: true,
                );
                if (confirm) {
                  final db = ref.read(databaseProvider);
                  await db.delete(db.bagWeights).go();
                  await db.delete(db.weighingSessions).go();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('បានសម្អាតទិន្នន័យជោគជ័យ!'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  }
                }
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  void _showCurrencyDialog(
    BuildContext context,
    WidgetRef ref,
    CurrencySettings settings,
    bool isDark,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
        ),
        title: Row(
          children: [
            const Icon(Icons.monetization_on_outlined, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              'ជ្រើសរើសរូបិយប័ណ្ណបង្ហាញ',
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
            children: AppCurrency.values.map((cur) {
              final isSelected = settings.currency == cur;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? (isDark ? AppColors.brandGreen : AppColors.primary)
                        : (isDark ? AppColors.darkBorder : AppColors.border),
                    width: isSelected ? 2 : 1,
                  ),
                  color: isSelected
                      ? (isDark ? AppColors.brandGreen : AppColors.primary).withValues(alpha: 0.1)
                      : (isDark ? const Color(0xFF18181B) : Colors.transparent),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  leading: CircleAvatar(
                    backgroundColor: isSelected
                        ? (isDark ? AppColors.brandGreen : AppColors.primary)
                        : (isDark ? Colors.white12 : Colors.grey.shade200),
                    foregroundColor: isSelected ? Colors.white : (isDark ? Colors.white70 : AppColors.textPrimary),
                    child: Text(cur.symbol, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  title: Text(
                    cur.labelKh,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    cur.subtitleKh,
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check_circle, color: isDark ? AppColors.brandGreen : AppColors.primary)
                      : null,
                  onTap: () {
                    ref.read(currencySettingsProvider.notifier).setCurrency(cur);
                    Navigator.of(ctx).pop();
                  },
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('បិទ'),
          ),
        ],
      ),
    );
  }

  void _showExchangeRateDialog(
    BuildContext context,
    WidgetRef ref,
    CurrencySettings settings,
    bool isDark,
  ) {
    final controller = TextEditingController(text: settings.exchangeRate.round().toString());
    const presets = [4000, 4050, 4100, 4120, 4150];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final currentVal = double.tryParse(controller.text) ?? settings.exchangeRate;
          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            title: Row(
              children: [
                const Icon(Icons.currency_exchange, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'អត្រាប្តូរប្រាក់ (Exchange Rate)',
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
                    'តម្លៃគិតជាប្រាក់រៀលក្នុង 1 ដុល្លារ (1 USD = ? KHR):',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.attach_money, color: AppColors.primary),
                      suffixText: '៛',
                      suffixStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      hintText: '4100',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  const Text('តម្លៃពេញនិយម:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: presets.map((p) {
                      final isSelected = controller.text == p.toString();
                      return ChoiceChip(
                        label: Text('$p ៛'),
                        selected: isSelected,
                        selectedColor: AppColors.primary.withValues(alpha: 0.2),
                        onSelected: (val) {
                          if (val) {
                            setState(() {
                              controller.text = p.toString();
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'គំរូការគណនាបម្លែងប្រាក់ (Live Preview):',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('1,000,000 ៛ =', style: TextStyle(fontSize: 13)),
                            Text(
                              currentVal > 0
                                  ? CurrencyFormatter.formatUsdFromDouble(1000000 / currentVal)
                                  : '\$0.00',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.brandGreen),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('\$100.00 =', style: TextStyle(fontSize: 13)),
                            Text(
                              CurrencyFormatter.formatKhr((100 * currentVal).round()),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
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
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  final rate = double.tryParse(controller.text.trim());
                  if (rate != null && rate > 0) {
                    ref.read(currencySettingsProvider.notifier).setExchangeRate(rate);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('បានកំណត់អត្រាប្តូរប្រាក់ 1\$ = ${CurrencyFormatter.formatNumber(rate.round())} ៛ រួចរាល់!'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  }
                },
                child: const Text('រក្សាទុក'),
              ),
            ],
          );
        },
      ),
    );
  }
}
